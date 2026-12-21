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

(define (compact id caption style height width selected run . leading)
  (identified
    (pressable (lambda (_) (run))
      (lambda (over held focused)
        `(box (min-height ,height width ,(if (number? width) width -1) flex-shrink 0 min-width 0 radius 4
               direction row align center gap 5 justify ,(if (eq? style 'icon) 'center 'start)
               clip #t padding (2 6) border-width 1
               border-color ,(lambda () (if (signal-get focused) (theme-token 'focus-ring) 0))
               bg ,(lambda ()
                     (cond ((selected) (theme-token 'selection))
                           ((or (signal-get over) (signal-get held)) (theme-token 'surface-hover))
                           ((eq? style 'solid) (theme-token 'accent))
                           (else 0))))
           ,@(if (pair? leading) (list (car leading)) '())
           ,@(if caption
                 (list (txt (if (eq? style 'icon) 16 12) 600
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

(define (workspace-dialog shown title id body close)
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
               (box (engine-id ,id width ,(lambda () (max 1 (min 440 (- (w) 28))))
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
         (view (identified
                 (mount-vnode `(scroll-view (min-height 0 min-width 0 direction column clip #t
                                              ,@(if (pair? fixed-height)
                                                    (list 'height (car fixed-height) 'flex-shrink 0)
                                                    '(flex 1)))
                                 ,body)) id)))
    (node-prop-set! view 'on-wheel
      (lambda (event)
        (let ((limit (max 0 (- (node-rect-h body) (node-rect-h view)))))
          (node-scroll-set! view 0.0 (max 0 (min limit (- (node-scroll-y view) (cadr event))))))
        'stop))
    (node-prop-set! view 'on-paint
      (lambda (dl x y w h)
        (let ((total (node-rect-h body)))
          (when (and (> total h) (> h 20))
            (let* ((thumb (max 18 (* h (/ h total))))
                   (fraction (min 1 (/ (node-scroll-y view) (- total h)))))
              (draw-quad! dl (- (+ x w) 5) (+ y (* (- h thumb) fraction))
                          3 thumb (theme-token 'border) 1.5))))))
    view))
