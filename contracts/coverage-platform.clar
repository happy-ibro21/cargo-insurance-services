(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-status (err u103))
(define-constant err-invalid-amount (err u104))

(define-map policies
  { policy-id: uint }
  {
    insured: principal,
    cargo-value: uint,
    coverage-amount: uint,
    risk-score: uint,
    status: (string-ascii 20),
    issued-at: uint
  }
)

(define-map claims
  { claim-id: uint }
  {
    policy-id: uint,
    claimant: principal,
    claim-amount: uint,
    status: (string-ascii 20),
    filed-at: uint,
    resolved-at: uint
  }
)

(define-map subrogation-cases
  { case-id: uint }
  {
    claim-id: uint,
    third-party: principal,
    recovery-amount: uint,
    status: (string-ascii 20),
    initiated-at: uint
  }
)

(define-data-var policy-nonce uint u0)
(define-data-var claim-nonce uint u0)
(define-data-var case-nonce uint u0)

(define-read-only (get-policy (policy-id uint))
  (map-get? policies { policy-id: policy-id })
)

(define-read-only (get-claim (claim-id uint))
  (map-get? claims { claim-id: claim-id })
)

(define-read-only (get-subrogation-case (case-id uint))
  (map-get? subrogation-cases { case-id: case-id })
)

(define-public (issue-policy 
  (cargo-value uint) 
  (coverage-amount uint) 
  (risk-score uint))
  (let
    (
      (policy-id (+ (var-get policy-nonce) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> cargo-value u0) err-invalid-amount)
    (asserts! (> coverage-amount u0) err-invalid-amount)
    (asserts! (is-none (map-get? policies { policy-id: policy-id })) err-already-exists)
    (map-set policies
      { policy-id: policy-id }
      {
        insured: tx-sender,
        cargo-value: cargo-value,
        coverage-amount: coverage-amount,
        risk-score: risk-score,
        status: "active",
        issued-at: stacks-block-height
      }
    )
    (var-set policy-nonce policy-id)
    (ok policy-id)
  )
)

(define-public (file-claim (policy-id uint) (claim-amount uint))
  (let
    (
      (policy (unwrap! (map-get? policies { policy-id: policy-id }) err-not-found))
      (claim-id (+ (var-get claim-nonce) u1))
    )
    (asserts! (is-eq (get status policy) "active") err-invalid-status)
    (asserts! (> claim-amount u0) err-invalid-amount)
    (asserts! (<= claim-amount (get coverage-amount policy)) err-invalid-amount)
    (map-set claims
      { claim-id: claim-id }
      {
        policy-id: policy-id,
        claimant: tx-sender,
        claim-amount: claim-amount,
        status: "pending",
        filed-at: stacks-block-height,
        resolved-at: u0
      }
    )
    (var-set claim-nonce claim-id)
    (ok claim-id)
  )
)

(define-public (process-claim (claim-id uint) (approved bool))
  (let
    (
      (claim (unwrap! (map-get? claims { claim-id: claim-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-eq (get status claim) "pending") err-invalid-status)
    (map-set claims
      { claim-id: claim-id }
      (merge claim { 
        status: (if approved "approved" "denied"),
        resolved-at: stacks-block-height
      })
    )
    (ok true)
  )
)

(define-public (initiate-subrogation 
  (claim-id uint) 
  (third-party principal) 
  (recovery-amount uint))
  (let
    (
      (claim (unwrap! (map-get? claims { claim-id: claim-id }) err-not-found))
      (case-id (+ (var-get case-nonce) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-eq (get status claim) "approved") err-invalid-status)
    (asserts! (> recovery-amount u0) err-invalid-amount)
    (map-set subrogation-cases
      { case-id: case-id }
      {
        claim-id: claim-id,
        third-party: third-party,
        recovery-amount: recovery-amount,
        status: "pending",
        initiated-at: stacks-block-height
      }
    )
    (var-set case-nonce case-id)
    (ok case-id)
  )
)

(define-public (update-subrogation-status (case-id uint) (new-status (string-ascii 20)))
  (let
    (
      (subrogation (unwrap! (map-get? subrogation-cases { case-id: case-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set subrogation-cases
      { case-id: case-id }
      (merge subrogation { status: new-status })
    )
    (ok true)
  )
)


;; title: coverage-platform
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

