(define-library (engine article)
  (export article-blocks)
  (import (scheme base) (engine widgets) (crafactory article-renderer))
  (begin
    (define article-blocks (make-markdown-renderer tone txt caps line compact pill))))
