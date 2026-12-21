(define (markdown-attr node key default)
  (let ((x (assq key (markdown-attributes node)))) (if x (cdr x) default)))

(define (markdown-prose n)
  (case (markdown-kind n)
    ((softbreak) " ")
    ((hardbreak) "\n")
    ((footnote-ref) (string-append "[" (markdown-attr n 'label "") "]"))
    (else (or (markdown-text n) (string-join (map markdown-prose (markdown-children n)) "")))))

;; The indexes point into the parsed block list, not into source text.
(define (markdown-headings blocks)
  (let loop ((xs blocks) (i 0) (out '()))
    (if (null? xs) (reverse out)
        (let ((node (car xs)))
          (loop (cdr xs) (+ i 1)
                (if (eq? (markdown-kind node) 'heading)
                    (cons (vector i (markdown-attr node 'level 2) (markdown-prose node)) out) out))))))

(define (document-title blocks fallback)
  (if (and (pair? blocks) (eq? (markdown-kind (car blocks)) 'heading)
           (= (markdown-attr (car blocks) 'level 2) 1))
      (markdown-prose (car blocks)) fallback))

(define (article-section blocks heading)
  (let* ((i (vector-ref heading 0)) (level (vector-ref heading 1))
         (suffix (drop blocks i)))
    (let scan ((xs (cdr suffix)) (out (list (car suffix))))
      (if (or (null? xs)
              (and (eq? (markdown-kind (car xs)) 'heading)
                   (<= (markdown-attr (car xs) 'level 2) level)))
          (reverse out)
          (scan (cdr xs) (cons (car xs) out))))))

(define (note-markdown-body text)
  (let-values (((header body) (split-frontmatter text))) body))

(define (document-parse id bytes)
  (markdown-blocks
    (markdown-parse id (string->utf8 (note-markdown-body (utf8->string bytes))) '(gfm obsidian))))

(define (document-wiki-targets blocks)
  (let walk ((rest blocks) (pending '()) (out '()))
    (cond ((null? rest)
           (if (null? pending) (reverse out) (walk (car pending) (cdr pending) out)))
          (else
           (let* ((node (car rest)) (kind (markdown-kind node))
                  (children (if (memq kind '(image embed wikilink)) '() (markdown-children node)))
                  (tail (if (eq? kind 'wikilink) (cons (markdown-attr node 'destination "") out) out)))
             (if (null? children) (walk (cdr rest) pending tail)
                 (walk children (cons (cdr rest) pending) tail)))))))
