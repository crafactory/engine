(define-record-type <store>
  (make-store root files groups stamps)
  store?
  (root store-root)
  (files store-files)
  (groups store-groups)
  (stamps store-stamps))

;; Create-only, restricted to a visible leaf at the Vault root. The OS
;; reserves names atomically, including names occupied by dangling symlinks.
(define (store-create-empty! snapshot leaf)
  (unless (visible-component? leaf) (error "Expected a visible Vault-root file name" leaf))
  (let ((root (store-root snapshot)))
    (unless (string=? root (fs-realpath root)) (error "Vault root changed" root))
    (guard (condition
            ((and (posix-error? condition) (eq? (posix-error-name condition) 'EEXIST)) #f))
      (close-port (open-file (path-join root leaf) binary-output
                             (+ open/nofollow open/create open/exclusive) #o600))
      #t)))

;; Publish a new, fully written root note without replacing an existing
;; entry. The temporary file is not indexed and is removed on failure.
(define (store-create-contents! snapshot leaf bytes)
  (unless (visible-component? leaf) (error "Expected a visible Vault-root file name" leaf))
  (let ((root (store-root snapshot)))
    (unless (string=? root (fs-realpath root)) (error "Vault root changed" root))
    (let ((temp (create-temp-file (path-join root ".engine-create-"))))
      (dynamic-wind
        (lambda () #f)
        (lambda ()
          (call-with-port (open-file temp binary-output open/nofollow)
            (lambda (p) (write-bytevector bytes p) (flush-output-port p)))
          (unless (string=? root (fs-realpath root)) (error "Vault root changed" root))
          (guard (condition
                  ((and (posix-error? condition) (eq? (posix-error-name condition) 'EEXIST)) #f))
            (create-hard-link temp (path-join root leaf))
            #t))
        (lambda () (fs-delete-file temp))))))

(define (visible-component? name)
  (and (> (string-length name) 0)
       (not (char=? (string-ref name 0) #\.))
       (not (or (string-index name #\/) (string-index name #\\)
                (string-index name (integer->char 0))))))

(define (parts path)
  (let ((n (string-length path)))
    (let scan ((i 0) (start 0) (out '()))
      (cond ((= i n) (reverse (cons (substring path start n) out)))
            ((char=? (string-ref path i) #\/)
             (scan (+ i 1) (+ i 1) (cons (substring path start i) out)))
            (else (scan (+ i 1) start out))))))

;; The classifier receives a leaf name and returns a kind symbol or #f.
(define (store-open directory classify)
  (let* ((root (fs-realpath directory)) (stat (fs-lstat root)) (visited 0)
         (files (make-hash-table string=?)) (groups (make-hash-table eq?))
         (stamps (make-hash-table string=?))
         (kinds '()))
    (define (walk folder prefix depth)
      (when (> depth 64) (error "Vault nesting exceeds 64 directories"))
      (for-each
        (lambda (entry)
          (set! visited (+ 1 visited))
          (when (> visited 50000) (error "Vault exceeds 50,000 directory entries"))
          (when (visible-component? entry)
            (let* ((path (path-join folder entry)) (relative (string-append prefix entry))
                   (info (fs-lstat path)))
              (when info
                (case (fs-stat-type info)
                  ((directory)
                   (when (string=? path (fs-realpath path))
                     (walk path (string-append relative "/") (+ depth 1))))
                  ((file)
                   (let ((kind (classify entry)))
                     (when kind
                       (unless (symbol? kind) (error "Store classifier must return a symbol or #f"))
                       (let ((prior (hash-table-ref/default groups kind '())))
                         (when (null? prior) (set! kinds (cons kind kinds)))
                         (hash-table-set! groups kind (cons relative prior)))
                       (hash-table-set! stamps relative
                         (list (fs-stat-size info) (fs-stat-mtime info) (fs-stat-ctime info) (fs-stat-mode info)))
                       (hash-table-set! files relative kind)))))))))
        (fs-list-directory folder)))
    (unless (and stat (eq? (fs-stat-type stat) 'directory)) (error "Choose a Vault directory"))
    (walk root "" 0)
    (for-each (lambda (kind)
                (hash-table-set! groups kind (list-sort string<? (hash-table-ref/default groups kind '()))))
              kinds)
    (make-store root files groups stamps)))

(define (store-paths snapshot kind)
  (hash-table-ref/default (store-groups snapshot) kind '()))

(define (store-observations snapshot kind)
  (map (lambda (path) (cons path (hash-table-ref/default (store-stamps snapshot) path #f)))
       (store-paths snapshot kind)))

(define (store-member? snapshot relative kind)
  (and kind (eq? kind (hash-table-ref/default (store-files snapshot) relative #f))))

(define (checked-file snapshot relative)
  (unless (hash-table-ref/default (store-files snapshot) relative #f)
    (error "Not an indexed file" relative))
  (let step ((directory (store-root snapshot)) (pending (parts relative)))
    (let* ((path (path-join directory (car pending))) (stat (fs-lstat path))
           (leaf? (null? (cdr pending))))
      (unless (and stat (eq? (fs-stat-type stat) (if leaf? 'file 'directory))
                   (string=? path (fs-realpath path)))
        (error "File moved or is not a regular file" relative))
      (if leaf? (values path (fs-stat-size stat)) (step path (cdr pending))))))

;; Return bytes (or #f on an over-budget file) and charged bytes. A file known
;; to be too big costs zero; a file that grows during reading costs the budget.
;; This is not a sandbox against concurrent replacement by another OS process.
(define (store-read/limit snapshot relative limit)
  (unless (and (exact-integer? limit) (>= limit 0)) (error "Invalid read budget" limit))
  (let-values (((path size) (checked-file snapshot relative)))
    (if (> size limit) (values #f 0)
        (let ((port (open-binary-input-file path)) (out (open-output-bytevector)))
          (dynamic-wind
            (lambda () #f)
            (lambda ()
              (let loop ((left limit))
                (let ((chunk (read-bytevector (min 16384 (+ left 1)) port)))
                  (cond ((eof-object? chunk) (values (get-output-bytevector out) (- limit left)))
                        ((> (bytevector-length chunk) left) (values #f limit))
                        (else (write-bytevector chunk out) (loop (- left (bytevector-length chunk))))))))
            (lambda () (close-port port)))))))

;; Compare the original bytes, stage a sibling via mkstemp, then publish by
;; rename. Recheck both bytes and identity immediately before publication.
;; This is an atomic replacement, not filesystem compare-and-swap or a sandbox
;; against concurrent path changes. It does not claim power-loss durability.
(define (store-replace! snapshot relative kind original replacement limit)
  (define (check-original)
    (let-values (((bytes used) (store-read/limit snapshot relative limit)))
      (unless (equal? bytes original)
        (error "File changed on disk; your draft was not saved." relative))))
  (unless (store-member? snapshot relative kind) (error "Not an indexed document" relative))
  (unless (and (exact-integer? limit) (>= limit 0)
               (<= (bytevector-length original) limit) (<= (bytevector-length replacement) limit))
    (error "Document exceeds edit limit" relative))
  (let-values (((path size) (checked-file snapshot relative)))
    (check-original)
    (if (equal? original replacement) 'unchanged
        (let* ((info (file-info path #f))
               (mode (file-info:mode info))
               (uid (file-info:uid info))
               (gid (file-info:gid info)))
          (unless (and (= uid (user-effective-uid)) (= 1 (file-info:nlinks info))
                       (= 0 (fxand mode #o7000)) (not (zero? (fxand mode #o200))))
            (error "Refusing to replace a read-only, shared, or specially permissioned file." relative))
          (let ((temp (create-temp-file (path-join (path-dirname path) ".engine-save-"))))
            (dynamic-wind
              (lambda () #f)
              (lambda ()
                (call-with-port (open-file temp binary-output open/nofollow)
                  (lambda (port) (write-bytevector replacement port) (flush-output-port port)))
                (unless (= gid (file-info:gid (file-info temp #f)))
                  (set-file-owner temp owner/unchanged gid))
                (fs-chmod temp (fxand mode #o777))
                (check-original)
                (let ((current (file-info path #f)))
                  (unless (and (= (file-info:device current) (file-info:device info))
                               (= (file-info:inode current) (file-info:inode info))
                               (= (file-info:nlinks current) 1) (= (file-info:mode current) mode)
                               (= (file-info:uid current) uid) (= (file-info:gid current) gid))
                    (error "File changed on disk; your draft was not saved." relative)))
                (fs-rename temp path)
                (set! temp #f)
                'saved)
              (lambda () (when temp (fs-delete-file temp)))))))))
