(define-library (engine vault)
  (export vault-open vault-root vault-notes vault-read vault-search-paths
          vault-search-text vault-resolve-wiki note-title note-markdown-body
          note-byte-limit vault-link-index vault-backlinks)
  (import (scheme base) (scheme char) (scheme file)
          (only (npl fs) fs-realpath fs-lstat fs-stat-type fs-stat-size
                fs-list-directory path-join)
          (only (npl list) filter)
          (only (npl hashtable) make-hash-table hash-table-set! hash-table-ref/default)
          (only (npl sort) list-sort)
          (only (npl string) string-contains-ci string-prefix? string-suffix-ci?
                string-index string-index-right string-trim-both)
          (fieldbook showcase))
  (include "vault.scm"))
