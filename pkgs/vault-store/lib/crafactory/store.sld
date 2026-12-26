(define-library (crafactory store)
  (export store-open store-root store-paths store-observations store-member?
          store-read/limit store-replace! store-create-empty! store-create-contents!)
  (import (scheme base) (scheme file)
          (only (npl fs) fs-realpath fs-lstat fs-stat-type fs-stat-size fs-stat-mtime fs-stat-ctime fs-stat-mode
                fs-list-directory fs-delete-file fs-rename fs-chmod path-join path-dirname)
          (only (npl unix) file-info file-info:device file-info:inode file-info:mode file-info:nlinks
                file-info:uid file-info:gid user-effective-uid set-file-owner owner/unchanged
                create-temp-file create-hard-link open-file binary-output open/nofollow open/create open/exclusive
                posix-error? posix-error-name)
          (only (npl bitwise) fxand)
          (only (npl sort) list-sort)
          (only (npl string) string-index)
          (only (npl hashtable) make-hash-table hash-table-ref/default hash-table-set!))
  (include "store.scm"))
