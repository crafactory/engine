(define-record-type <base-index>
  (make-base-index rows total unsupported)
  base-index?
  (rows base-index-rows)
  (total base-index-total)
  (unsupported base-index-unsupported))

(define (base-index-partial? index)
  (or (> (base-index-unsupported index) 0)
      (< (length (base-index-rows index)) (base-index-total index))))

;; Shared read-only snapshot for Base and Dataview. A missing row means we could not read that note;
;; an empty property map on a readable row is still a valid, visible note.
(define (vault-base-index vault)
  (let* ((paths (vault-notes vault)) (total (length paths)))
    (let scan ((rest paths) (left (* 8 1024 1024)) (attempts 1024) (rows '()) (unsupported 0))
      (if (or (null? rest) (= attempts 0) (= left 0))
          (make-base-index (reverse rows) total unsupported)
          (let ((path (car rest)))
            (let-values (((row used partial?)
                          (guard (_ (else (values #f 0 #f)))
                            (let-values (((data cost) (vault-read-note/limit vault path (min left (* 256 1024)))))
                              (if (not data) (values #f cost #f)
                                  (guard (_ (else (values #f cost #f)))
                                    (let-values (((fields partial?) (properties-read (utf8->string data))))
                                      (values (make-base-row path fields) cost partial?))))))))
              (scan (cdr rest) (- left used) (- attempts 1)
                    (if row (cons row rows) rows) (if partial? (+ unsupported 1) unsupported))))))))
