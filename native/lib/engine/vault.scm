(define-record-type <vault>
  (make-vault store notes exact folded stems names)
  vault?
  (store vault-store)
  (notes vault-notes)
  (exact vault-exact)
  (folded vault-folded)
  (stems vault-stems)
  (names vault-names))

(define (lookup table key) (hash-table-ref/default table key #f))
(define (remember! table key path)
  (hash-table-set! table key (if (lookup table key) 'ambiguous path)))

(define note-byte-limit (* 4 1024 1024))
(define note-edit-limit (* 512 1024))

(define (vault-root vault) (store-root (vault-store vault)))
(define (vault-canvases vault) (store-paths (vault-store vault) 'canvas))
(define (vault-base-files vault) (store-paths (vault-store vault) 'base))
(define (vault-note? vault path) (store-member? (vault-store vault) path 'note))
(define (vault-canvas? vault path) (store-member? (vault-store vault) path 'canvas))
(define (vault-observations vault)
  (list (store-observations (vault-store vault) 'note)
        (store-observations (vault-store vault) 'canvas)
        (store-observations (vault-store vault) 'base)))

(define (markdown-path? path)
  (or (string-suffix-ci? ".md" path) (string-suffix-ci? ".markdown" path)))

(define (visible-component? name)
  (and (> (string-length name) 0)
       (not (char=? (string-ref name 0) #\.))
       (not (or (string-index name #\/) (string-index name #\\)
                (string-index name (integer->char 0))))))

(define (path-parts path)
  (let ((n (string-length path)))
    (let scan ((i 0) (start 0) (out '()))
      (cond ((= i n) (reverse (cons (substring path start n) out)))
            ((char=? (string-ref path i) #\/)
             (scan (+ i 1) (+ i 1) (cons (substring path start i) out)))
            (else (scan (+ i 1) start out))))))

(define (vault-open directory)
  (let* ((store (store-open directory
                   (lambda (path) (cond ((markdown-path? path) 'note)
                                        ((string-suffix-ci? ".canvas" path) 'canvas)
                                        ((string-suffix-ci? ".base" path) 'base)
                                        (else #f)))))
         (notes (store-paths store 'note)))
    (let ((exact (make-hash-table string=?)) (folded (make-hash-table string=?))
          (stems (make-hash-table string=?)) (names (make-hash-table string=?)))
      (for-each
        (lambda (path)
          (let* ((stem (substring path 0 (string-index-right path #\.)))
                 (slash (string-index-right path #\/))
                 (base (if slash (substring path (+ slash 1) (string-length path)) path)))
            (hash-table-set! exact path path)
            (remember! folded (string-foldcase path) path)
            (remember! stems (string-foldcase stem) path)
            (remember! names (string-append "/" (string-foldcase base)) path)
            (remember! names (string-foldcase (note-title path)) path)))
        notes)
      (make-vault store notes exact folded stems names))))

(define (vault-read-kind vault relative kind limit)
  (unless (store-member? (vault-store vault) relative kind) (error "Not an indexed document" relative))
  (let-values (((bytes used) (store-read/limit (vault-store vault) relative limit)))
    (or bytes (error "Document exceeds read limit" relative))))

(define (vault-read vault relative)
  (vault-read-kind vault relative 'note note-byte-limit))

(define (vault-read-edit vault relative)
  (vault-read-kind vault relative 'note note-edit-limit))

(define (vault-save-note! vault relative original replacement)
  (store-replace! (vault-store vault) relative 'note original replacement note-edit-limit))

(define (vault-capture! vault title unique?)
  (let next ((i 1))
    (let ((relative (string-append title (if (= i 1) "" (string-append " " (number->string i))) ".md")))
      (cond ((store-create-empty! (vault-store vault) relative) relative)
            (unique? (if (< i 1000) (next (+ i 1)) (error "Too many untitled notes in this Vault")))
            (else relative)))))

(define (vault-recover-copy! vault bytes)
  (unless (<= (bytevector-length bytes) note-edit-limit) (error "Recovery copy exceeds edit limit"))
  (let next ((i 1))
    (let ((path (if (= i 1) "Recovered.md" (string-append "Recovered " (number->string i) ".md"))))
      (cond ((store-create-contents! (vault-store vault) path bytes) path)
            ((< i 1000) (next (+ i 1)))
            (else (error "Too many recovered notes in this Vault"))))))

(define (vault-read-note/limit vault relative limit)
  (unless (vault-note? vault relative) (error "Not an indexed note" relative))
  (store-read/limit (vault-store vault) relative (min limit note-byte-limit)))

(define (vault-read-canvas vault relative)
  (vault-read-kind vault relative 'canvas (* 1024 1024)))

(define (vault-read-base vault relative)
  (vault-read-kind vault relative 'base (* 64 1024)))

(define (vault-save-canvas! vault relative original replacement)
  (store-replace! (vault-store vault) relative 'canvas original replacement (* 1024 1024)))

(define (vault-search-paths vault query)
  (let ((query (string-trim-both query)))
    (if (string=? query "") (vault-notes vault)
        (filter (lambda (relative) (string-contains-ci relative query)) (vault-notes vault)))))

;; An explicit content scan, not one I/O sweep per keypress. Return matches
;; and whether the byte/attempt budget or an unreadable note left gaps.
(define (vault-search-text vault query)
  (let ((query (string-trim-both query)))
    (if (string=? query "") (values (vault-notes vault) #f)
        (let scan ((notes (vault-notes vault)) (left (* 16 1024 1024))
                   (attempts 512) (matches '()) (partial? #f))
          (cond ((null? notes) (values (reverse matches) partial?))
                ((or (= attempts 0) (<= left 0))
                 (values (append (reverse matches)
                                 (filter (lambda (path) (string-contains-ci path query)) notes))
                         #t))
                (else
                 (let ((note (car notes)))
                   (let-values
                     (((found? used skipped?)
                       (guard (_ (else (values #f 0 #t)))
                         (let-values (((data used) (store-read/limit (vault-store vault) note
                                                                      (min note-byte-limit left))))
                           (if data
                               (guard (_ (else (values #f used #t)))
                                 (values (string-contains-ci (utf8->string data) query) used #f))
                               (values #f used #t))))))
                     (scan (cdr notes) (- left used) (- attempts 1)
                           (if (or found? (string-contains-ci note query)) (cons note matches) matches)
                           (or partial? skipped?))))))))))

(define (note-title path)
  (let* ((slash (string-index-right path #\/))
         (name (if slash (substring path (+ slash 1) (string-length path)) path))
         (dot (string-index-right name #\.)))
    (if (and dot (markdown-path? name)) (substring name 0 dot) name)))

(define (vault-resolve-wiki vault source raw)
  (let* ((hash (string-index raw #\#))
         (fragment (and hash (substring raw (+ hash 1) (string-length raw))))
         (target (if hash (substring raw 0 hash) raw))
         (name (if (string-prefix? "./" target) (substring target 2 (string-length target)) target))
         (slash (string-index-right source #\/))
         (parent (if slash (substring source 0 (+ slash 1)) "")))
    (define (path-candidate p)
      (if (markdown-path? p)
          (or (lookup (vault-exact vault) p) (lookup (vault-folded vault) (string-foldcase p)))
          (lookup (vault-stems vault) (string-foldcase p))))
    (let ((path
            (cond ((string=? name "") (and fragment (string=? target "") (lookup (vault-exact vault) source)))
                  ((not (let loop ((parts (path-parts name)))
                          (or (null? parts)
                              (and (visible-component? (car parts)) (loop (cdr parts)))))) #f)
                  (else (or (path-candidate name) (path-candidate (string-append parent name))
                            (and (not (string-index name #\/))
                                 (if (markdown-path? name)
                                     ;; Preserve the explicit extension for a unique basename match.
                                     (lookup (vault-names vault) (string-append "/" (string-foldcase name)))
                                     (lookup (vault-names vault) (string-foldcase (note-title name))))))))))
      (and (string? path) (cons path fragment)))))

;; The graph owns both adjacency directions. The filesystem budget remains
;; an Engine policy; parsing or I/O errors leave explicit coverage gaps.
(define (vault-link-index vault)
  (let ((index (graph-empty)))
    (let scan ((paths (vault-notes vault)) (attempts 128) (left (* 256 1024)))
      (cond ((null? paths) index)
            ((or (= attempts 0) (<= left 0)) (graph-mark-partial! index) index)
            (else
             (let* ((from (car paths))
                    (used (guard (_ (else (graph-mark-partial! index) 0))
                            (let-values (((data charge) (store-read/limit (vault-store vault) from left)))
                              (guard (_ (else (graph-mark-partial! index) charge))
                                (if data
                                    (graph-add-source! index from
                                      (filter string?
                                        (map (lambda (raw)
                                               (let ((target (vault-resolve-wiki vault from raw)))
                                                 (and target (car target))))
                                             (document-wiki-targets (document-parse from data)))))
                                    (graph-mark-partial! index))
                                charge)))))
               (scan (cdr paths) (- attempts 1) (- left used))))))))

(define (vault-backlinks index path) (graph-neighbors index path 'incoming))
