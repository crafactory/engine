(define-record-type <graph>
  (make-graph forward reverse indexed partial)
  graph?
  (forward graph-forward)
  (reverse graph-reverse)
  (indexed graph-coverage graph-coverage-set!)
  (partial graph-partial? graph-partial-set!))

(define (graph-empty)
  (make-graph (make-hash-table string=?) (make-hash-table string=?) 0 #f))

(define (get table key) (hash-table-ref/default table key #f))
(define (graph-source-indexed? g source) (and (get (graph-forward g) source) #t))
(define (graph-mark-partial! g) (graph-partial-set! g #t))

;; A snapshot builder may commit each source exactly once. Indexing the empty
;; outgoing set matters: readers can distinguish a scanned leaf from missing
;; coverage. Consumers cannot mutate adjacency lists through this API.
(define (graph-add-source! g from targets)
  (unless (and (string? from) (list? targets)) (error "Invalid graph source" from))
  (when (graph-source-indexed? g from) (error "Source already indexed" from))
  (let ((seen (make-hash-table string=?)) (edges '()))
    (for-each (lambda (to)
                (unless (string? to) (error "Invalid graph target" to))
                (unless (or (string=? from to) (get seen to))
                  (hash-table-set! seen to #t)
                  (set! edges (cons to edges))))
              targets)
    (hash-table-set! (graph-forward g) from (list-sort string<? edges))
    (for-each (lambda (to)
                (let ((prior (get (graph-reverse g) to)))
                  (hash-table-set! (graph-reverse g) to (cons from (or prior '())))))
              edges)
    (graph-coverage-set! g (+ 1 (graph-coverage g)))))

(define (graph-neighbors g node direction)
  (case direction
    ((outgoing) (map (lambda (s) s) (or (get (graph-forward g) node) '())))
    ((incoming) (list-sort string<? (or (get (graph-reverse g) node) '())))
    (else (error "Unknown edge direction" direction))))

;; BFS in sorted adjacency order. Return the chain or #f, and whether an
;; explicit hop/visit budget or an incomplete snapshot prevents a verdict.
;; A path found in a partial snapshot is valid but may not be globally shortest.
(define (graph-shortest-path g start goal max-hops max-visits)
  (unless (and (string? start) (string? goal) (exact-integer? max-hops) (>= max-hops 0)
               (exact-integer? max-visits) (> max-visits 0))
    (error "Invalid graph query bounds"))
  (let ((seen (make-hash-table string=?)) (count 1))
    (hash-table-set! seen start #t)
    (let bfs ((front (list (list start))) (back '()) (hops 0) (limited? (graph-partial? g)))
      (cond
        ((null? front)
         (if (null? back) (values #f limited?)
             (bfs (reverse back) '() (+ hops 1) limited?)))
        ((string=? (caar front) goal) (values (reverse (car front)) (graph-partial? g)))
        (else
         (let next ((xs (or (get (graph-forward g) (caar front)) '()))
                    (queue back) (partial? limited?))
           (cond ((null? xs) (bfs (cdr front) queue hops partial?))
                 ((get seen (car xs)) (next (cdr xs) queue partial?))
                 ((or (= hops max-hops) (= count max-visits)) (next (cdr xs) queue #t))
                 (else
                  (hash-table-set! seen (car xs) #t)
                  (set! count (+ count 1))
                  (next (cdr xs) (cons (cons (car xs) (car front)) queue) partial?)))))))))
