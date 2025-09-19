
;; title: DeepSeaTech
;; version: 1.0.0
;; summary: A synthetic assets platform for deep ocean exploration and marine technology exposure
;; description: This contract manages synthetic assets representing different marine technology sectors,
;;              ocean exploration ventures, and underwater research projects, providing investors
;;              with exposure to the deep sea technology industry.

;; traits
(define-trait asset-trait
  (
    (get-balance (principal) (response uint uint))
    (transfer (uint principal principal) (response bool uint))
  )
)

;; token definitions
(define-fungible-token deepsea-token)

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u401))
(define-constant ERR-INSUFFICIENT-BALANCE (err u402))
(define-constant ERR-INVALID-AMOUNT (err u403))
(define-constant ERR-ASSET-NOT-FOUND (err u404))
(define-constant ERR-ALREADY-EXISTS (err u405))
(define-constant ERR-PAUSED (err u406))

;; Asset categories for marine technology exposure
(define-constant UNDERWATER-ROBOTICS u1)
(define-constant DEEP-SEA-MINING u2)
(define-constant MARINE-BIOTECHNOLOGY u3)
(define-constant OCEAN-ENERGY u4)
(define-constant SUBSEA-INFRASTRUCTURE u5)

;; data vars
(define-data-var contract-paused bool false)
(define-data-var total-assets-created uint u0)
(define-data-var platform-fee-rate uint u100) ;; 1% in basis points (100/10000)

;; data maps
(define-map synthetic-assets
  { asset-id: uint }
  {
    name: (string-ascii 64),
    category: uint,
    total-supply: uint,
    price: uint, ;; in microSTX
    creator: principal,
    active: bool,
    created-at: uint
  }
)

(define-map user-asset-balances
  { user: principal, asset-id: uint }
  { balance: uint }
)

(define-map asset-performance
  { asset-id: uint }
  {
    initial-price: uint,
    current-price: uint,
    total-volume: uint,
    last-updated: uint
  }
)

(define-map authorized-operators
  { operator: principal }
  { authorized: bool }
)

;; public functions

;; Initialize contract - sets up initial state
(define-public (initialize)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set authorized-operators { operator: CONTRACT-OWNER } { authorized: true })
    (ok true)
  )
)

;; Create a new synthetic asset
(define-public (create-synthetic-asset
    (name (string-ascii 64))
    (category uint)
    (initial-supply uint)
    (initial-price uint))
  (let
    (
      (asset-id (+ (var-get total-assets-created) u1))
    )
    (begin
      (asserts! (not (var-get contract-paused)) ERR-PAUSED)
      (asserts! (> initial-supply u0) ERR-INVALID-AMOUNT)
      (asserts! (> initial-price u0) ERR-INVALID-AMOUNT)
      (asserts! (and (>= category u1) (<= category u5)) ERR-INVALID-AMOUNT)

      ;; Create the asset
      (map-set synthetic-assets
        { asset-id: asset-id }
        {
          name: name,
          category: category,
          total-supply: initial-supply,
          price: initial-price,
          creator: tx-sender,
          active: true,
          created-at: block-height
        }
      )

      ;; Initialize performance tracking
      (map-set asset-performance
        { asset-id: asset-id }
        {
          initial-price: initial-price,
          current-price: initial-price,
          total-volume: u0,
          last-updated: block-height
        }
      )

      ;; Give initial supply to creator
      (map-set user-asset-balances
        { user: tx-sender, asset-id: asset-id }
        { balance: initial-supply }
      )

      ;; Update total assets counter
      (var-set total-assets-created asset-id)

      (ok asset-id)
    )
  )
)

;; Purchase synthetic asset shares
(define-public (purchase-asset (asset-id uint) (amount uint))
  (let
    (
      (asset-data (unwrap! (map-get? synthetic-assets { asset-id: asset-id }) ERR-ASSET-NOT-FOUND))
      (asset-price (get price asset-data))
      (total-cost (* amount asset-price))
      (current-balance (default-to u0 (get balance (map-get? user-asset-balances { user: tx-sender, asset-id: asset-id }))))
    )
    (begin
      (asserts! (not (var-get contract-paused)) ERR-PAUSED)
      (asserts! (get active asset-data) ERR-ASSET-NOT-FOUND)
      (asserts! (> amount u0) ERR-INVALID-AMOUNT)

      ;; Transfer STX payment
      (try! (stx-transfer? total-cost tx-sender (get creator asset-data)))

      ;; Update user balance
      (map-set user-asset-balances
        { user: tx-sender, asset-id: asset-id }
        { balance: (+ current-balance amount) }
      )

      ;; Update performance metrics
      (update-asset-performance asset-id amount asset-price)

      (ok true)
    )
  )
)

;; Sell synthetic asset shares
(define-public (sell-asset (asset-id uint) (amount uint))
  (let
    (
      (asset-data (unwrap! (map-get? synthetic-assets { asset-id: asset-id }) ERR-ASSET-NOT-FOUND))
      (asset-price (get price asset-data))
      (total-value (* amount asset-price))
      (platform-fee (/ (* total-value (var-get platform-fee-rate)) u10000))
      (user-payout (- total-value platform-fee))
      (current-balance (default-to u0 (get balance (map-get? user-asset-balances { user: tx-sender, asset-id: asset-id }))))
    )
    (begin
      (asserts! (not (var-get contract-paused)) ERR-PAUSED)
      (asserts! (get active asset-data) ERR-ASSET-NOT-FOUND)
      (asserts! (> amount u0) ERR-INVALID-AMOUNT)
      (asserts! (>= current-balance amount) ERR-INSUFFICIENT-BALANCE)

      ;; Update user balance
      (map-set user-asset-balances
        { user: tx-sender, asset-id: asset-id }
        { balance: (- current-balance amount) }
      )

      ;; Transfer payout to user
      (try! (as-contract (stx-transfer? user-payout tx-sender tx-sender)))

      ;; Update performance metrics
      (update-asset-performance asset-id amount asset-price)

      (ok user-payout)
    )
  )
)

;; Update asset price (only authorized operators)
(define-public (update-asset-price (asset-id uint) (new-price uint))
  (let
    (
      (asset-data (unwrap! (map-get? synthetic-assets { asset-id: asset-id }) ERR-ASSET-NOT-FOUND))
      (operator-auth (default-to false (get authorized (map-get? authorized-operators { operator: tx-sender }))))
    )
    (begin
      (asserts! operator-auth ERR-NOT-AUTHORIZED)
      (asserts! (> new-price u0) ERR-INVALID-AMOUNT)

      ;; Update asset price
      (map-set synthetic-assets
        { asset-id: asset-id }
        (merge asset-data { price: new-price })
      )

      ;; Update performance tracking
      (map-set asset-performance
        { asset-id: asset-id }
        (merge
          (unwrap-panic (map-get? asset-performance { asset-id: asset-id }))
          { current-price: new-price, last-updated: block-height }
        )
      )

      (ok true)
    )
  )
)

;; Authorize/deauthorize operators
(define-public (set-operator-authorization (operator principal) (authorized bool))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set authorized-operators { operator: operator } { authorized: authorized })
    (ok true)
  )
)

;; Pause/unpause contract
(define-public (set-contract-paused (paused bool))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (var-set contract-paused paused)
    (ok true)
  )
)

;; read only functions

;; Get asset information
(define-read-only (get-asset-info (asset-id uint))
  (map-get? synthetic-assets { asset-id: asset-id })
)

;; Get user's balance for a specific asset
(define-read-only (get-user-asset-balance (user principal) (asset-id uint))
  (default-to u0 (get balance (map-get? user-asset-balances { user: user, asset-id: asset-id })))
)

;; Get asset performance data
(define-read-only (get-asset-performance (asset-id uint))
  (map-get? asset-performance { asset-id: asset-id })
)

;; Get total number of assets created
(define-read-only (get-total-assets-created)
  (var-get total-assets-created)
)

;; Check if contract is paused
(define-read-only (is-contract-paused)
  (var-get contract-paused)
)

;; Get platform fee rate
(define-read-only (get-platform-fee-rate)
  (var-get platform-fee-rate)
)

;; Check if user is authorized operator
(define-read-only (is-authorized-operator (operator principal))
  (default-to false (get authorized (map-get? authorized-operators { operator: operator })))
)

;; Get category name
(define-read-only (get-category-name (category-id uint))
  (if (is-eq category-id UNDERWATER-ROBOTICS)
    "Underwater Robotics"
    (if (is-eq category-id DEEP-SEA-MINING)
      "Deep-Sea Mining"
      (if (is-eq category-id MARINE-BIOTECHNOLOGY)
        "Marine Biotechnology"
        (if (is-eq category-id OCEAN-ENERGY)
          "Ocean Energy"
          (if (is-eq category-id SUBSEA-INFRASTRUCTURE)
            "Subsea Infrastructure"
            "Unknown Category"
          )
        )
      )
    )
  )
)

;; Calculate portfolio value for a user
(define-read-only (get-user-portfolio-value (user principal))
  (let
    (
      (total-assets (var-get total-assets-created))
    )
    (fold calculate-portfolio-value-for-asset (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10) { user: user, total-value: u0 })
  )
)

;; private functions

;; Update asset performance metrics
(define-private (update-asset-performance (asset-id uint) (volume uint) (price uint))
  (let
    (
      (current-performance (unwrap-panic (map-get? asset-performance { asset-id: asset-id })))
      (new-total-volume (+ (get total-volume current-performance) (* volume price)))
    )
    (map-set asset-performance
      { asset-id: asset-id }
      (merge current-performance
        {
          total-volume: new-total-volume,
          last-updated: block-height
        }
      )
    )
  )
)

;; Helper function for portfolio value calculation
(define-private (calculate-portfolio-value-for-asset
    (asset-id uint)
    (acc { user: principal, total-value: uint }))
  (let
    (
      (user-balance (get-user-asset-balance (get user acc) asset-id))
      (asset-info (map-get? synthetic-assets { asset-id: asset-id }))
    )
    (match asset-info
      asset-data
        (let
          (
            (asset-value (* user-balance (get price asset-data)))
          )
          { user: (get user acc), total-value: (+ (get total-value acc) asset-value) }
        )
      { user: (get user acc), total-value: (get total-value acc) }
    )
  )
)
