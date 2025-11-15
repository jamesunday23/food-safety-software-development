(define-constant ERR-UNAUTHORIZED (err u100))
(define-constant ERR-NOT-FOUND (err u102))

(define-data-var owner principal tx-sender)
(define-data-var facility-count uint u0)
(define-data-var log-count uint u0)

(define-map facilities { id: uint } { name: (string-ascii 128), owner: principal, created: uint })
(define-map allergen-logs { id: uint } { facility-id: uint, allergen: (string-ascii 64), location: (string-ascii 128) })
(define-map temperature-logs { id: uint } { facility-id: uint, celsius: int, timestamp: uint })
(define-map compliance-records { facility-id: uint } { score: uint, violations: uint, last-review: uint })

(define-public (register-facility (name (string-ascii 128)))
  (let ((fid (var-get facility-count)))
    (begin
      (map-set facilities { id: fid } { name: name, owner: tx-sender, created: burn-block-height })
      (var-set facility-count (+ fid u1))
      (ok fid)
    )
  )
)

(define-public (log-allergen (fid uint) (allergen (string-ascii 64)) (location (string-ascii 128)))
  (match (map-get? facilities { id: fid })
    facility
    (if (is-eq (get owner facility) tx-sender)
      (let ((lid (var-get log-count)))
        (begin
          (map-set allergen-logs { id: lid } { facility-id: fid, allergen: allergen, location: location })
          (var-set log-count (+ lid u1))
          (ok lid)
        )
      )
      ERR-UNAUTHORIZED
    )
    ERR-NOT-FOUND
  )
)

(define-public (log-temperature (fid uint) (celsius int))
  (match (map-get? facilities { id: fid })
    facility
    (if (is-eq (get owner facility) tx-sender)
      (let ((lid (var-get log-count)))
        (begin
          (map-set temperature-logs { id: lid } { facility-id: fid, celsius: celsius, timestamp: burn-block-height })
          (var-set log-count (+ lid u1))
          (ok lid)
        )
      )
      ERR-UNAUTHORIZED
    )
    ERR-NOT-FOUND
  )
)

(define-public (submit-compliance (fid uint) (score uint) (violations uint))
  (if (is-eq (var-get owner) tx-sender)
    (begin
      (map-set compliance-records { facility-id: fid } { score: score, violations: violations, last-review: burn-block-height })
      (ok true)
    )
    ERR-UNAUTHORIZED
  )
)

(define-read-only (get-facility (fid uint))
  (map-get? facilities { id: fid })
)

(define-read-only (get-allergen-log (lid uint))
  (map-get? allergen-logs { id: lid })
)

(define-read-only (get-temperature-log (lid uint))
  (map-get? temperature-logs { id: lid })
)

(define-read-only (get-compliance-record (fid uint))
  (map-get? compliance-records { facility-id: fid })
)