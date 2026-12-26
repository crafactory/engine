(define-library (engine article)
  (export article-blocks)
  (import (scheme base) (engine widgets) (crafactory article-renderer))
  (begin
    (define (article-blocks blocks open known? width hook)
      ((make-markdown-renderer tone txt caps line compact pill hook) blocks open known? width))))
