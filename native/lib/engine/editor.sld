(define-library (engine editor)
  (export editor-surface editor-rows editor-visual-rows editor-row-index editor-inline-runs
          editor-bytes editor-text editor-remap)
  (import (scheme base) (scheme cxr) (scheme char) (npl ui) (engine widgets)
          (only (npl bitwise) fxand)
          (only (npl binary) utf8->string/strict)
          (only (crafactory document) document-parse note-markdown-body markdown-attr
                document-live-tables document-table-cell-literal document-table-structure-plan)
          (only (crafactory properties) split-frontmatter)
          (only (mynpl markdown) markdown-kind markdown-children markdown-byte-range)
          (only (npl ui async) ui-current-window-handle)
          (only (npl ui draw) draw-quad! draw-text! draw-push-clip! draw-pop-clip!)
          (npl ui text-edit)
          (only (npl ui native) MOD-SHIFT MOD-CTRL MOD-SUPER
                KEY-LEFT KEY-RIGHT KEY-UP KEY-DOWN KEY-HOME KEY-END KEY-ENTER KEY-DELETE KEY-BACKSPACE
                EVT-IME-COMMIT ui-clipboard-get ui-clipboard-set ui-window-set-ime-rect)
          (only (npl ui scene) DIRTY-PAINT node-mark-dirty! node-prop-set! node-absolute-xy node-focused?))
  (include "editor-table.scm" "editor.scm"))
