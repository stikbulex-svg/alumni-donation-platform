;; Alumni Donation Platform Smart Contract
;; Transparent tracking of university alumni donations and project expenditures

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-invalid-project (err u102))
(define-constant err-project-not-verified (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-insufficient-funds (err u105))
(define-constant err-project-not-active (err u106))
(define-constant err-invalid-donation (err u107))
(define-constant err-invalid-expenditure (err u108))
(define-constant err-already-verified (err u109))
(define-constant err-not-found (err u110))

;; Project status constants
(define-constant status-active u1)
(define-constant status-funded u2)
(define-constant status-completed u3)
(define-constant status-cancelled u4)

;; Data Variables
(define-data-var project-nonce uint u0)
(define-data-var donation-nonce uint u0)
(define-data-var expenditure-nonce uint u0)

;; Data Maps

;; Store administrator authorization
(define-map administrators principal bool)

;; Store project information
(define-map projects
  uint
  {
    creator: principal,
    name: (string-ascii 100),
    description: (string-ascii 500),
    funding-goal: uint,
    total-raised: uint,
    total-spent: uint,
    verified: bool,
    status: uint,
    created-at: uint
  }
)

;; Store donation records
(define-map donations
  uint
  {
    donor: principal,
    project-id: uint,
    amount: uint,
    timestamp: uint
  }
)

;; Store expenditure records
(define-map expenditures
  uint
  {
    project-id: uint,
    amount: uint,
    description: (string-ascii 200),
    timestamp: uint,
    recorded-by: principal
  }
)

;; Track donations by project
(define-map project-donation-count uint uint)

;; Track expenditures by project
(define-map project-expenditure-count uint uint)

;; Track donation IDs by alumni
(define-map alumni-donation-list
  { donor: principal, index: uint }
  uint
)

;; Track total donation count per alumni
(define-map alumni-donation-count principal uint)

;; Private Functions

;; Check if caller is administrator
(define-private (is-administrator (caller principal))
  (default-to false (map-get? administrators caller))
)

;; Check if caller is contract owner
(define-private (is-contract-owner (caller principal))
  (is-eq caller contract-owner)
)

;; Check if project exists
(define-private (project-exists (project-id uint))
  (is-some (map-get? projects project-id))
)

;; Get current block height as timestamp
(define-private (get-timestamp)
  stacks-block-height
)

;; Public Functions

;; Initialize contract owner as first administrator
(map-set administrators contract-owner true)

;; Register a new administrator (only owner)
(define-public (register-administrator (admin principal))
  (begin
    (asserts! (is-contract-owner tx-sender) err-owner-only)
    (ok (map-set administrators admin true))
  )
)

;; Remove an administrator (only owner)
(define-public (remove-administrator (admin principal))
  (begin
    (asserts! (is-contract-owner tx-sender) err-owner-only)
    (asserts! (not (is-eq admin contract-owner)) err-not-authorized)
    (ok (map-set administrators admin false))
  )
)

;; Create a new campus project
(define-public (create-project
  (name (string-ascii 100))
  (description (string-ascii 500))
  (funding-goal uint))
  (let
    (
      (project-id (+ (var-get project-nonce) u1))
      (timestamp (get-timestamp))
    )
    (asserts! (> funding-goal u0) err-invalid-amount)
    (map-set projects project-id {
      creator: tx-sender,
      name: name,
      description: description,
      funding-goal: funding-goal,
      total-raised: u0,
      total-spent: u0,
      verified: false,
      status: status-active,
      created-at: timestamp
    })
    (map-set project-donation-count project-id u0)
    (map-set project-expenditure-count project-id u0)
    (var-set project-nonce project-id)
    (ok project-id)
  )
)

;; Verify a project (administrators only)
(define-public (verify-project (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects project-id) err-invalid-project))
    )
    (asserts! (is-administrator tx-sender) err-not-authorized)
    (asserts! (not (get verified project)) err-already-verified)
    (ok (map-set projects project-id (merge project { verified: true })))
  )
)

;; Update project status (creator or administrator)
(define-public (update-project-status (project-id uint) (new-status uint))
  (let
    (
      (project (unwrap! (map-get? projects project-id) err-invalid-project))
    )
    (asserts! (or
      (is-eq tx-sender (get creator project))
      (is-administrator tx-sender)
    ) err-not-authorized)
    (asserts! (or
      (is-eq new-status status-active)
      (is-eq new-status status-funded)
      (is-eq new-status status-completed)
      (is-eq new-status status-cancelled)
    ) err-invalid-project)
    (ok (map-set projects project-id (merge project { status: new-status })))
  )
)

;; Make a donation to a project
(define-public (donate-to-project (project-id uint) (amount uint))
  (let
    (
      (project (unwrap! (map-get? projects project-id) err-invalid-project))
      (donation-id (+ (var-get donation-nonce) u1))
      (timestamp (get-timestamp))
      (current-raised (get total-raised project))
      (donor-count (default-to u0 (map-get? alumni-donation-count tx-sender)))
    )
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (get verified project) err-project-not-verified)
    (asserts! (is-eq (get status project) status-active) err-project-not-active)
    
    ;; Transfer STX from donor to contract
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    
    ;; Record donation
    (map-set donations donation-id {
      donor: tx-sender,
      project-id: project-id,
      amount: amount,
      timestamp: timestamp
    })
    
    ;; Update project total raised
    (map-set projects project-id (merge project {
      total-raised: (+ current-raised amount)
    }))
    
    ;; Update donation count for project
    (map-set project-donation-count project-id
      (+ (default-to u0 (map-get? project-donation-count project-id)) u1)
    )
    
    ;; Track donation for alumni
    (map-set alumni-donation-list
      { donor: tx-sender, index: donor-count }
      donation-id
    )
    (map-set alumni-donation-count tx-sender (+ donor-count u1))
    
    (var-set donation-nonce donation-id)
    (ok donation-id)
  )
)

;; Record an expenditure for a project (creator or administrator)
(define-public (record-expenditure
  (project-id uint)
  (amount uint)
  (description (string-ascii 200)))
  (let
    (
      (project (unwrap! (map-get? projects project-id) err-invalid-project))
      (expenditure-id (+ (var-get expenditure-nonce) u1))
      (timestamp (get-timestamp))
      (current-spent (get total-spent project))
      (current-raised (get total-raised project))
      (available-balance (- current-raised current-spent))
    )
    (asserts! (or
      (is-eq tx-sender (get creator project))
      (is-administrator tx-sender)
    ) err-not-authorized)
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (<= amount available-balance) err-insufficient-funds)
    
    ;; Record expenditure
    (map-set expenditures expenditure-id {
      project-id: project-id,
      amount: amount,
      description: description,
      timestamp: timestamp,
      recorded-by: tx-sender
    })
    
    ;; Update project total spent
    (map-set projects project-id (merge project {
      total-spent: (+ current-spent amount)
    }))
    
    ;; Update expenditure count for project
    (map-set project-expenditure-count project-id
      (+ (default-to u0 (map-get? project-expenditure-count project-id)) u1)
    )
    
    (var-set expenditure-nonce expenditure-id)
    (ok expenditure-id)
  )
)

;; Read-only Functions

;; Get project details
(define-read-only (get-project-details (project-id uint))
  (map-get? projects project-id)
)

;; Get donation details
(define-read-only (get-donation-details (donation-id uint))
  (map-get? donations donation-id)
)

;; Get expenditure details
(define-read-only (get-expenditure-details (expenditure-id uint))
  (map-get? expenditures expenditure-id)
)

;; Get project balance (raised minus spent)
(define-read-only (get-project-balance (project-id uint))
  (match (map-get? projects project-id)
    project (ok (- (get total-raised project) (get total-spent project)))
    err-invalid-project
  )
)

;; Get total donations for a project
(define-read-only (get-total-donations (project-id uint))
  (match (map-get? projects project-id)
    project (ok (get total-raised project))
    err-invalid-project
  )
)

;; Get total spent for a project
(define-read-only (get-total-spent (project-id uint))
  (match (map-get? projects project-id)
    project (ok (get total-spent project))
    err-invalid-project
  )
)

;; Get donation count for a project
(define-read-only (get-project-donation-count (project-id uint))
  (ok (default-to u0 (map-get? project-donation-count project-id)))
)

;; Get expenditure count for a project
(define-read-only (get-project-expenditure-count (project-id uint))
  (ok (default-to u0 (map-get? project-expenditure-count project-id)))
)

;; Get alumni donation by index
(define-read-only (get-alumni-donation-by-index (donor principal) (index uint))
  (map-get? alumni-donation-list { donor: donor, index: index })
)

;; Get total donation count for an alumni
(define-read-only (get-alumni-donation-count (donor principal))
  (ok (default-to u0 (map-get? alumni-donation-count donor)))
)

;; Check if address is administrator
(define-read-only (check-is-administrator (address principal))
  (ok (is-administrator address))
)

;; Get current project nonce
(define-read-only (get-project-nonce)
  (ok (var-get project-nonce))
)

;; Get current donation nonce
(define-read-only (get-donation-nonce)
  (ok (var-get donation-nonce))
)

;; Get current expenditure nonce
(define-read-only (get-expenditure-nonce)
  (ok (var-get expenditure-nonce))
)

;; Check if project is verified
(define-read-only (is-project-verified (project-id uint))
  (match (map-get? projects project-id)
    project (ok (get verified project))
    err-invalid-project
  )
)

;; Get project status
(define-read-only (get-project-status (project-id uint))
  (match (map-get? projects project-id)
    project (ok (get status project))
    err-invalid-project
  )
)

;; Calculate funding progress percentage (scaled by 100)
(define-read-only (get-funding-progress (project-id uint))
  (match (map-get? projects project-id)
    project
      (let
        (
          (goal (get funding-goal project))
          (raised (get total-raised project))
        )
        (if (> goal u0)
          (ok (/ (* raised u100) goal))
          (ok u0)
        )
      )
    err-invalid-project
  )
)

;; Calculate spending efficiency (spent/raised percentage, scaled by 100)
(define-read-only (get-spending-efficiency (project-id uint))
  (match (map-get? projects project-id)
    project
      (let
        (
          (raised (get total-raised project))
          (spent (get total-spent project))
        )
        (if (> raised u0)
          (ok (/ (* spent u100) raised))
          (ok u0)
        )
      )
    err-invalid-project
  )
)

;; title: alumni-donation-tracker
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

