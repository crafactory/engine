(define-library (engine editor)
  (export editor-surface editor-rows editor-visual-rows editor-row-index editor-inline-runs
          editor-bytes editor-text editor-remap)
  (import (scheme base) (scheme cxr) (scheme char) (npl ui) (engine widgets)
          (only (npl bitwise) fxand)
          (only (npl binary) utf8->string/strict)
          (only (crafactory document) document-parse note-markdown-body markdown-attr)
          (only (crafactory properties) split-frontmatter)
          (only (mynpl markdown) markdown-kind markdown-children markdown-byte-range)
          (only (npl ui async) ui-current-window-handle)
          (only (npl ui draw) draw-quad! draw-text!)
          (npl ui text-edit)
          (only (npl ui native) MOD-SHIFT MOD-CTRL MOD-SUPER
                KEY-LEFT KEY-RIGHT KEY-UP KEY-DOWN KEY-HOME KEY-END KEY-ENTER KEY-DELETE KEY-BACKSPACE
                ui-window-set-ime-rect)
          (only (npl ui scene) DIRTY-PAINT node-mark-dirty! node-prop-set! node-absolute-xy node-focused?))
  (include "editor.scm"))
