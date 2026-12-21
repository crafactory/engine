(define-library (engine base-index)
  (export vault-base-index base-index-rows base-index-total base-index-unsupported base-index-partial?)
  (import (scheme base) (engine vault) (crafactory properties) (crafactory base-query))
  (include "base-index.scm"))
