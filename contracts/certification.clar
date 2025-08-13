;; Certification Contract
;; Manages certifications and quality assurance

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u400))
(define-constant ERR-CERT-NOT-FOUND (err u401))
(define-constant ERR-INVALID-INPUT (err u402))
(define-constant ERR-CERT-EXPIRED (err u403))
(define-constant ERR-INVALID-AUTHORITY (err u404))

;; Data Variables
(define-data-var next-cert-id uint u1)

;; Data Maps
(define-map certifications
  { cert-id: uint }
  {
    target-type: (string-ascii 10), ;; "farm" or "batch"
    target-id: uint,
    cert-type: (string-ascii 50),
    issuing-authority: principal,
    issue-date: uint,
    expiration-date: uint,
    status: (string-ascii 20),
    certificate-hash: (buff 32),
    notes: (string-ascii 200)
  }
)

(define-map authorized-authorities
  { authority: principal }
  {
    name: (string-ascii 100),
    authorized-types: (list 10 (string-ascii 50)),
    authorized-by: principal,
    authorization-date: uint
  }
)

(define-map target-certifications
  { target-type: (string-ascii 10), target-id: uint }
  { cert-ids: (list 20 uint) }
)

(define-map certification-audits
  { cert-id: uint, audit-id: uint }
  {
    auditor: principal,
    audit-date: uint,
    result: (string-ascii 20),
    findings: (string-ascii 500),
    next-audit-date: uint
  }
)

(define-map cert-audit-count
  { cert-id: uint }
  { count: uint }
)

;; Private Functions
(define-private (is-valid-cert-type (cert-type (string-ascii 50)))
  (or
    (is-eq cert-type "organic")
    (or
      (is-eq cert-type "fair-trade")
      (or
        (is-eq cert-type "non-gmo")
        (or (is-eq cert-type "halal") (is-eq cert-type "kosher"))
      )
    )
  )
)

(define-private (is-valid-target-type (target-type (string-ascii 10)))
  (or (is-eq target-type "farm") (is-eq target-type "batch"))
)

(define-private (is-authorized-authority (authority principal) (cert-type (string-ascii 50)))
  (match (map-get? authorized-authorities { authority: authority })
    auth-data
      (is-some (index-of (get authorized-types auth-data) cert-type))
    false
  )
)

;; Public Functions

;; Authorize certification authority (admin only)
(define-public (authorize-authority
  (authority principal)
  (name (string-ascii 100))
  (authorized-types (list 10 (string-ascii 50)))
)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> (len name) u0) ERR-INVALID-INPUT)
    (asserts! (> (len authorized-types) u0) ERR-INVALID-INPUT)

    (map-set authorized-authorities
      { authority: authority }
      {
        name: name,
        authorized-types: authorized-types,
        authorized-by: tx-sender,
        authorization-date: block-height
      }
    )
    (ok true)
  )
)

;; Issue new certification
(define-public (issue-certification
  (target-type (string-ascii 10))
  (target-id uint)
  (cert-type (string-ascii 50))
  (validity-period uint)
  (certificate-hash (buff 32))
  (notes (string-ascii 200))
)
  (let
    (
      (cert-id (var-get next-cert-id))
      (expiration-date (+ block-height validity-period))
    )
    (asserts! (is-valid-target-type target-type) ERR-INVALID-INPUT)
    (asserts! (is-valid-cert-type cert-type) ERR-INVALID-INPUT)
    (asserts! (is-authorized-authority tx-sender cert-type) ERR-NOT-AUTHORIZED)
    (asserts! (> validity-period u0) ERR-INVALID-INPUT)

    (map-set certifications
      { cert-id: cert-id }
      {
        target-type: target-type,
        target-id: target-id,
        cert-type: cert-type,
        issuing-authority: tx-sender,
        issue-date: block-height,
        expiration-date: expiration-date,
        status: "active",
        certificate-hash: certificate-hash,
        notes: notes
      }
    )

    ;; Add to target certifications list
    (let ((current-certs (default-to { cert-ids: (list) }
                          (map-get? target-certifications { target-type: target-type, target-id: target-id }))))
      (map-set target-certifications
        { target-type: target-type, target-id: target-id }
        { cert-ids: (unwrap! (as-max-len? (append (get cert-ids current-certs) cert-id) u20) ERR-INVALID-INPUT) }
      )
    )

    (map-set cert-audit-count
      { cert-id: cert-id }
      { count: u0 }
    )

    (var-set next-cert-id (+ cert-id u1))
    (ok cert-id)
  )
)

;; Update certification status
(define-public (update-certification-status
  (cert-id uint)
  (new-status (string-ascii 20))
)
  (let ((cert (unwrap! (map-get? certifications { cert-id: cert-id }) ERR-CERT-NOT-FOUND)))
    (asserts! (is-eq tx-sender (get issuing-authority cert)) ERR-NOT-AUTHORIZED)
    (asserts!
      (or
        (is-eq new-status "active")
        (or (is-eq new-status "suspended") (is-eq new-status "revoked"))
      )
      ERR-INVALID-INPUT
    )

    (map-set certifications
      { cert-id: cert-id }
      (merge cert { status: new-status })
    )
    (ok true)
  )
)

;; Record audit results
(define-public (record-audit
  (cert-id uint)
  (result (string-ascii 20))
  (findings (string-ascii 500))
  (next-audit-period uint)
)
  (let
    (
      (cert (unwrap! (map-get? certifications { cert-id: cert-id }) ERR-CERT-NOT-FOUND))
      (audit-count-data (unwrap! (map-get? cert-audit-count { cert-id: cert-id }) ERR-CERT-NOT-FOUND))
      (audit-id (get count audit-count-data))
      (next-audit-date (+ block-height next-audit-period))
    )
    (asserts! (is-eq tx-sender (get issuing-authority cert)) ERR-NOT-AUTHORIZED)
    (asserts!
      (or
        (is-eq result "passed")
        (or (is-eq result "failed") (is-eq result "conditional"))
      )
      ERR-INVALID-INPUT
    )

    (map-set certification-audits
      { cert-id: cert-id, audit-id: audit-id }
      {
        auditor: tx-sender,
        audit-date: block-height,
        result: result,
        findings: findings,
        next-audit-date: next-audit-date
      }
    )

    (map-set cert-audit-count
      { cert-id: cert-id }
      { count: (+ audit-id u1) }
    )

    ;; Update certification status based on audit result
    (if (is-eq result "failed")
      (map-set certifications
        { cert-id: cert-id }
        (merge cert { status: "suspended" })
      )
      true
    )

    (ok audit-id)
  )
)

;; Renew certification
(define-public (renew-certification
  (cert-id uint)
  (new-validity-period uint)
  (new-certificate-hash (buff 32))
)
  (let ((cert (unwrap! (map-get? certifications { cert-id: cert-id }) ERR-CERT-NOT-FOUND)))
    (asserts! (is-eq tx-sender (get issuing-authority cert)) ERR-NOT-AUTHORIZED)
    (asserts! (> new-validity-period u0) ERR-INVALID-INPUT)

    (map-set certifications
      { cert-id: cert-id }
      (merge cert {
        issue-date: block-height,
        expiration-date: (+ block-height new-validity-period),
        status: "active",
        certificate-hash: new-certificate-hash
      })
    )
    (ok true)
  )
)

;; Read-only Functions

;; Get certification information
(define-read-only (get-certification-info (cert-id uint))
  (map-get? certifications { cert-id: cert-id })
)

;; Verify certification validity
(define-read-only (verify-certification (cert-id uint))
  (match (map-get? certifications { cert-id: cert-id })
    cert
      (and
        (is-eq (get status cert) "active")
        (< block-height (get expiration-date cert))
      )
    false
  )
)

;; Get certifications for target
(define-read-only (get-target-certifications (target-type (string-ascii 10)) (target-id uint))
  (map-get? target-certifications { target-type: target-type, target-id: target-id })
)

;; Get audit information
(define-read-only (get-audit-info (cert-id uint) (audit-id uint))
  (map-get? certification-audits { cert-id: cert-id, audit-id: audit-id })
)

;; Get audit count for certification
(define-read-only (get-audit-count (cert-id uint))
  (match (map-get? cert-audit-count { cert-id: cert-id })
    count-data (get count count-data)
    u0
  )
)

;; Check if authority is authorized
(define-read-only (is-authority-authorized (authority principal))
  (is-some (map-get? authorized-authorities { authority: authority }))
)

;; Get authority information
(define-read-only (get-authority-info (authority principal))
  (map-get? authorized-authorities { authority: authority })
)

;; Check if certification is expired
(define-read-only (is-certification-expired (cert-id uint))
  (match (map-get? certifications { cert-id: cert-id })
    cert (>= block-height (get expiration-date cert))
    true
  )
)

;; Get total certifications
(define-read-only (get-total-certifications)
  (- (var-get next-cert-id) u1)
)
