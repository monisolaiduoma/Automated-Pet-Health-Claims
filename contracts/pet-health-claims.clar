(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u100))
(define-constant ERR_CLAIM_NOT_FOUND (err u101))
(define-constant ERR_CLAIM_ALREADY_PROCESSED (err u102))
(define-constant ERR_INSUFFICIENT_BALANCE (err u103))
(define-constant ERR_INVALID_AMOUNT (err u104))
(define-constant ERR_INVALID_ORACLE (err u105))
(define-constant ERR_CLAIM_EXPIRED (err u106))
(define-constant ERR_INVALID_PET_ID (err u107))

(define-data-var claim-counter uint u0)
(define-data-var contract-balance uint u0)
(define-data-var oracle-address principal CONTRACT_OWNER)

(define-map claims
  uint
  {
    pet-owner: principal,
    pet-id: (string-ascii 32),
    vet-receipt-hash: (buff 32),
    claim-amount: uint,
    submission-block: uint,
    status: (string-ascii 16),
    oracle-verification: bool
  }
)

(define-map pets
  (string-ascii 32)
  {
    owner: principal,
    name: (string-ascii 32),
    breed: (string-ascii 32),
    age: uint,
    policy-active: bool,
    max-claim-amount: uint
  }
)

(define-map user-balances principal uint)

(define-public (register-pet (pet-id (string-ascii 32)) (name (string-ascii 32)) (breed (string-ascii 32)) (age uint) (max-claim-amount uint))
  (let ((existing-pet (map-get? pets pet-id)))
    (if (is-some existing-pet)
      ERR_INVALID_PET_ID
      (begin
        (map-set pets pet-id {
          owner: tx-sender,
          name: name,
          breed: breed,
          age: age,
          policy-active: true,
          max-claim-amount: max-claim-amount
        })
        (ok pet-id)
      )
    )
  )
)

(define-public (submit-claim (pet-id (string-ascii 32)) (vet-receipt-hash (buff 32)) (claim-amount uint))
  (let (
    (pet-info (unwrap! (map-get? pets pet-id) ERR_INVALID_PET_ID))
    (claim-id (+ (var-get claim-counter) u1))
  )
    (if (not (get policy-active pet-info))
      ERR_INVALID_PET_ID
      (if (> claim-amount (get max-claim-amount pet-info))
        ERR_INVALID_AMOUNT
        (if (not (is-eq tx-sender (get owner pet-info)))
          ERR_NOT_AUTHORIZED
          (begin
            (map-set claims claim-id {
              pet-owner: tx-sender,
              pet-id: pet-id,
              vet-receipt-hash: vet-receipt-hash,
              claim-amount: claim-amount,
              submission-block: block-height,
              status: "pending",
              oracle-verification: false
            })
            (var-set claim-counter claim-id)
            (ok claim-id)
          )
        )
      )
    )
  )
)

(define-public (oracle-verify-claim (claim-id uint) (verification-result bool))
  (let ((claim-info (unwrap! (map-get? claims claim-id) ERR_CLAIM_NOT_FOUND)))
    (if (not (is-eq tx-sender (var-get oracle-address)))
      ERR_NOT_AUTHORIZED
      (if (not (is-eq (get status claim-info) "pending"))
        ERR_CLAIM_ALREADY_PROCESSED
        (begin
          (map-set claims claim-id (merge claim-info {
            oracle-verification: verification-result,
            status: (if verification-result "verified" "rejected")
          }))
          (ok verification-result)
        )
      )
    )
  )
)

(define-public (process-claim-payout (claim-id uint))
  (let (
    (claim-info (unwrap! (map-get? claims claim-id) ERR_CLAIM_NOT_FOUND))
    (claim-amount (get claim-amount claim-info))
    (pet-owner (get pet-owner claim-info))
  )
    (if (not (is-eq tx-sender (var-get oracle-address)))
      ERR_NOT_AUTHORIZED
      (if (not (is-eq (get status claim-info) "verified"))
        ERR_CLAIM_ALREADY_PROCESSED
        (if (< (var-get contract-balance) claim-amount)
          ERR_INSUFFICIENT_BALANCE
          (begin
            (var-set contract-balance (- (var-get contract-balance) claim-amount))
            (map-set user-balances pet-owner (+ (default-to u0 (map-get? user-balances pet-owner)) claim-amount))
            (map-set claims claim-id (merge claim-info { status: "paid" }))
            (ok claim-amount)
          )
        )
      )
    )
  )
)

(define-public (withdraw-funds (amount uint))
  (let ((user-balance (default-to u0 (map-get? user-balances tx-sender))))
    (if (> amount user-balance)
      ERR_INSUFFICIENT_BALANCE
      (begin
        (map-set user-balances tx-sender (- user-balance amount))
        (try! (as-contract (stx-transfer? amount tx-sender tx-sender)))
        (ok amount)
      )
    )
  )
)

(define-public (fund-contract (amount uint))
  (begin
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (var-set contract-balance (+ (var-get contract-balance) amount))
    (ok amount)
  )
)

(define-public (set-oracle (new-oracle principal))
  (if (not (is-eq tx-sender CONTRACT_OWNER))
    ERR_NOT_AUTHORIZED
    (begin
      (var-set oracle-address new-oracle)
      (ok new-oracle)
    )
  )
)

(define-public (deactivate-pet-policy (pet-id (string-ascii 32)))
  (let ((pet-info (unwrap! (map-get? pets pet-id) ERR_INVALID_PET_ID)))
    (if (not (is-eq tx-sender (get owner pet-info)))
      ERR_NOT_AUTHORIZED
      (begin
        (map-set pets pet-id (merge pet-info { policy-active: false }))
        (ok true)
      )
    )
  )
)

(define-read-only (get-claim (claim-id uint))
  (map-get? claims claim-id)
)

(define-read-only (get-pet (pet-id (string-ascii 32)))
  (map-get? pets pet-id)
)

(define-read-only (get-user-balance (user principal))
  (default-to u0 (map-get? user-balances user))
)

(define-read-only (get-contract-balance)
  (var-get contract-balance)
)

(define-read-only (get-oracle-address)
  (var-get oracle-address)
)

(define-read-only (get-claim-counter)
  (var-get claim-counter)
)

(define-read-only (is-claim-expired (claim-id uint) (expiry-blocks uint))
  (let ((claim-info (map-get? claims claim-id)))
    (match claim-info
      claim-data (> block-height (+ (get submission-block claim-data) expiry-blocks))
      false
    )
  )
)