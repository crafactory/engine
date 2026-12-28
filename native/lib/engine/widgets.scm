(define (engine-palette dark?)
  (define (ink dark light) (if dark? dark light))
  (extend-theme (if dark? dark-theme light-theme)
    'bg (ink #x171919FF #xFAFAF9FF)
    'surface (ink #x1D201FFF #xFFFFFFFF)
    'surface-alt (ink #x222524FF #xF5F5F3FF)
    'rail (ink #x171A19FF #xECEDEAFF)
    'surface-hover (ink #x2C3130FF #xEAECE8FF)
    'surface-active (ink #x303936FF #xE1ECE6FF)
    'selection (ink #x303C37FF #xE0EBE5FF)
    'border (ink #x353A38FF #xDDDFDBFF)
    'text (ink #xE6EBE8FF #x202522FF)
    'text-muted (ink #x9DAAA4FF #x515D56FF)
    'accent (ink #xA1D5BDFF #x225A45FF)
    'accent-hover (ink #xB9E6CFFF #x194835FF)
    'accent-text (ink #x172B22FF #xFFFFFFFF)
    'focus-ring (ink #xA1D5BDFF #x286B50FF)
    'warning (ink #xECC794FF #x855423FF)
    'danger (ink #xF1A9A2FF #x983831FF)
    'radius-md 5.0 'font-sm 12.0 'font-md 13.0))

(define (tone role) (lambda () (theme-token role)))
(define (txt size weight role value)
  `(text (font-size ,size weight ,weight color ,(tone role) wrap word) ,value))
(define (caps value) (txt 11 700 'text-muted value))
(define (line) `(box (height 1 flex-shrink 0 bg ,(tone 'border))))
(define (divider) `(box (width 1 flex-shrink 0 bg ,(tone 'border))))
(define (fill-space) '(box (flex 1 min-width 0 min-height 0)))

(define (identified node id)
  (node-prop-set! node 'engine-id id)
  node)

;; Lucide LayoutDashboard and Table2, 24-unit viewBox (ISC/MIT).
;; https://github.com/lucide-icons/lucide/tree/main/icons
(define (rail-glyph icon)
  (define p (make-path))
  (define (rect x y w h r)
    (let ((right (+ x w)) (bottom (+ y h)))
      (path-move-to! p (+ x r) y)
      (path-line-to! p (- right r) y)
      (path-quad-to! p right y right (+ y r))
      (path-line-to! p right (- bottom r))
      (path-quad-to! p right bottom (- right r) bottom)
      (path-line-to! p (+ x r) bottom)
      (path-quad-to! p x bottom x (- bottom r))
      (path-line-to! p x (+ y r))
      (path-quad-to! p x y (+ x r) y)
      (path-close! p)))
  (case icon
    ((layout-dashboard) (rect 3 3 7 9 1) (rect 14 3 7 5 1) (rect 14 12 7 9 1) (rect 3 16 7 5 1))
    ((table-2) (rect 3 3 18 18 2)
               (path-move-to! p 3 9) (path-line-to! p 21 9)
               (path-move-to! p 9 3) (path-line-to! p 9 21)))
  (canvas 19 19 (lambda (painter _w _h)
    (painter-scale! painter (/ 19.0 24.0))
    (painter-path! painter p (theme-token 'text) 2.0 #f))))

(define (compact id caption style height width selected run . leading)
  (identified
    (pressable (lambda (_) (run))
      (lambda (over held focused)
        `(box (min-height ,height width ,(if (number? width) width -1) flex-shrink 0 min-width 0 radius 4
               direction ,(if (eq? style 'rail-label) 'column 'row) align center
               gap ,(if (eq? style 'rail-label) 0 5)
               justify ,(if (memq style '(icon rail-label)) 'center 'start)
               clip #t padding ,(if (eq? style 'rail-label) '(1 1) '(2 6)) border-width 1
               border-color ,(lambda () (if (signal-get focused) (theme-token 'focus-ring) 0))
               bg ,(lambda ()
                     (cond ((selected) (theme-token 'selection))
                           ((or (signal-get over) (signal-get held)) (theme-token 'surface-hover))
                           ((eq? style 'solid) (theme-token 'accent))
                           (else 0))))
           ,@(if (pair? leading) (list (car leading)) '())
           ,@(if caption
                 (list (txt (case style ((icon) 16) ((rail-label) 9) (else 12)) 600
                            (case style ((accent) 'accent) ((quiet) 'text-muted)
                              ((solid) 'accent-text) (else 'text)) caption))
                 '()))))
    id))

(define (pill caption role)
  `(box (padding (2 6) radius 4 bg ,(tone 'surface-hover) flex-shrink 0)
     ,(txt 10 700 role caption)))

(define (row-fragment vnode)
  (let ((node (mount-vnode vnode)))
    (node-prop-set! node 'direction 'row)
    (node-prop-set! node 'min-width 0)
    (node-prop-set! node 'clip #t)
    node))

(define (workspace-dialog shown title id body close . wide)
  (define (w) (vector-ref (signal-get window-size-signal) 0))
  (define (h) (vector-ref (signal-get window-size-signal) 1))
  ;; ui-show adds a flow fragment. Anchor that host at the workspace origin
  ;; as well as the portal so the overlay never inherits the status bar's y.
  `(box (position absolute x 0 y 0 width 0 height 0)
     ,(ui-show shown
        (lambda ()
          `(portal (position absolute x 0 y 0 width ,w height ,h
                     focus-trap #t
                     on-key-down ,(lambda (event)
                                    (if (= (car event) KEY-ESCAPE)
                                        (begin (close) 'stop) #f)))
             (box (width ,w height ,h align center justify center bg #x10161399
                   on-click ,(lambda (_) 'stop))
               (box (engine-id ,id width ,(lambda () (max 1 (min (if (null? wide) 440 (car wide)) (- (w) 28))))
                     max-height ,(lambda () (max 1 (- (h) 26))) clip #t
                     direction column padding 16 gap 10 radius 9 bg ,(tone 'surface)
                     border-width 1 border-color ,(tone 'border)
                     shadow-color #x00000066 shadow-blur 15)
                 (box (direction row align center gap 5)
                   ,(txt 18 700 'text title)
                   ,(fill-space)
                   ,(compact (list id 'close) #f 'icon 28 28 (lambda () #f) close
                             (ui-icon 8 15 (tone 'text-muted))))
                 ,(body))))))))

(define (scroll-area id content . fixed-height)
  (let* ((body (mount-vnode content))
         (remember (and (pair? fixed-height) (pair? (cdr fixed-height)) (cadr fixed-height)))
         (view (identified
                 (mount-vnode `(scroll-view (min-height 0 min-width 0 direction column clip #t
                                              ,@(if (pair? fixed-height)
                                                    (list 'height (car fixed-height) 'flex-shrink 0)
                                                    '(flex 1)))
                                 ,body)) id)))
    (define (set-offset! y)
      (when remember (vector-set! remember 0 y))
      (node-scroll-set! view 0.0 y))
    (when remember (set-offset! (vector-ref remember 0)))
    (node-prop-set! view 'on-wheel
      (lambda (event)
        (let ((limit (max 0 (- (node-rect-h body) (node-rect-h view)))))
          (set-offset! (max 0 (min limit (- (node-scroll-y view) (cadr event))))))
        'stop))
    (node-prop-set! view 'on-paint
      (lambda (dl x y w h)
        (let ((total (node-rect-h body)))
          (when (and remember (> (node-scroll-y view) (max 0 (- total h))))
            (set-offset! (max 0 (- total h))))
          (when (and (> total h) (> h 20))
            (let* ((thumb (max 18 (* h (/ h total))))
                   (fraction (min 1 (/ (node-scroll-y view) (- total h)))))
              (draw-quad! dl (- (+ x w) 5) (+ y (* (- h thumb) fraction))
                          3 thumb (theme-token 'border) 1.5))))))
    view))
