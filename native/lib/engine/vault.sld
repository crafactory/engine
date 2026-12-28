(define-library (engine vault)
  (export vault-open vault-root vault-notes vault-note? vault-read vault-read-note/limit
          vault-canvases vault-canvas? vault-read-canvas vault-save-canvas! vault-search-paths
          vault-base-files vault-read-base
          vault-search-text vault-resolve-wiki note-title note-markdown-body
          note-byte-limit note-edit-limit vault-read-edit vault-save-note! vault-capture! vault-link-index vault-backlinks
          vault-observations vault-recover-copy!)
  (import (scheme base) (scheme char)
          (only (npl list) filter)
          (only (npl hashtable) make-hash-table hash-table-set! hash-table-ref/default)
          (only (npl string) string-contains-ci string-prefix? string-suffix-ci?
                string-index string-index-right string-trim-both)
          (crafactory store) (crafactory graph) (crafactory document))
  (include "vault.scm"))
