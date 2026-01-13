;; title: QuantumMint
;; version: 1.0.0
;; summary: Quantum tech protocol providing synthetic exposure to computational breakthroughs
;; description: This contract enables users to gain exposure to quantum computing advancements
;; through tokenized positions, staking mechanisms, and breakthrough event tracking.

;; traits
;;

;; token definitions
;; Define the fungible token QMINT representing quantum exposure
(define-fungible-token qmint-token)

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-insufficient-balance (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-already-staked (err u104))
(define-constant err-not-staked (err u105))
(define-constant err-lock-period-active (err u106))
(define-constant err-invalid-metric (err u107))
(define-constant err-metric-not-found (err u108))

;; Quantum breakthrough categories
(define-constant breakthrough-qubit u1)
(define-constant breakthrough-algorithm u2)
(define-constant breakthrough-hardware u3)
(define-constant breakthrough-software u4)
(define-constant breakthrough-error-correction u5)

;; Initial supply and multipliers
(define-constant initial-supply u1000000000000) ;; 1 million tokens with 6 decimals
(define-constant stake-reward-multiplier u100) ;; 1% per period in basis points
(define-constant min-stake-amount u1000000) ;; Minimum 1 token stake
(define-constant stake-lock-period u144) ;; ~24 hours in blocks (assuming 10 min blocks)

;; data vars
;;
(define-data-var total-staked uint u0)
(define-data-var breakthrough-count uint u0)
(define-data-var protocol-enabled bool true)
(define-data-var base-quantum-index uint u1000000) ;; Starting index at 1.0 (6 decimals)

;; data maps
;;
;; User staking positions
(define-map stakes
    principal
    {
        amount: uint,
        staked-at: uint,
        rewards-accumulated: uint
    }
)

;; Quantum breakthrough events
(define-map breakthroughs
    uint
    {
        category: uint,
        impact-score: uint,
        timestamp: uint,
        description: (string-ascii 256),
        researcher: (optional principal)
    }
)

;; Quantum metrics tracking (qubit count, coherence time, gate fidelity, etc.)
(define-map quantum-metrics
    (string-ascii 64)
    {
        value: uint,
        last-updated: uint,
        validator: principal
    }
)

;; Oracle validators for quantum data
(define-map authorized-oracles principal bool)

;; User exposure multipliers based on participation
(define-map user-multipliers principal uint)

;; public functions
;;

;; Initialize the contract by minting initial supply to contract owner
(define-public (initialize)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (try! (ft-mint? qmint-token initial-supply contract-owner))
        (ok true)
    )
)

;; Mint new QMINT tokens (owner only, for ecosystem growth)
(define-public (mint (amount uint) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (> amount u0) err-invalid-amount)
        (try! (ft-mint? qmint-token amount recipient))
        (ok true)
    )
)

;; Transfer QMINT tokens
(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
    (begin
        (asserts! (is-eq tx-sender sender) err-not-authorized)
        (asserts! (> amount u0) err-invalid-amount)
        (try! (ft-transfer? qmint-token amount sender recipient))
        (match memo to-print (print to-print) 0x)
        (ok true)
    )
)

;; Stake QMINT tokens to earn rewards based on quantum breakthroughs
(define-public (stake (amount uint))
    (let
        (
            (sender tx-sender)
            (current-stake (get-stake sender))
        )
        (asserts! (var-get protocol-enabled) err-not-authorized)
        (asserts! (>= amount min-stake-amount) err-invalid-amount)
        (asserts! (is-none current-stake) err-already-staked)

        ;; Transfer tokens to contract
        (try! (ft-transfer? qmint-token amount sender (as-contract tx-sender)))

        ;; Record stake
        (map-set stakes sender {
            amount: amount,
            staked-at: stacks-block-height,
            rewards-accumulated: u0
        })

        ;; Update total staked
        (var-set total-staked (+ (var-get total-staked) amount))

        (ok true)
    )
)

;; Unstake tokens and claim rewards
(define-public (unstake)
    (let
        (
            (sender tx-sender)
            (stake-info (unwrap! (get-stake sender) err-not-staked))
            (staked-amount (get amount stake-info))
            (staked-at (get staked-at stake-info))
            (rewards (calculate-rewards sender))
        )
        (asserts! (>= stacks-block-height (+ staked-at stake-lock-period)) err-lock-period-active)

        ;; Transfer staked tokens back
        (try! (as-contract (ft-transfer? qmint-token staked-amount tx-sender sender)))

        ;; Transfer rewards if any
        (if (> rewards u0)
            (try! (as-contract (ft-transfer? qmint-token rewards tx-sender sender)))
            true
        )

        ;; Update total staked
        (var-set total-staked (- (var-get total-staked) staked-amount))

        ;; Remove stake record
        (map-delete stakes sender)

        (ok {unstaked: staked-amount, rewards: rewards})
    )
)

;; Claim accumulated rewards without unstaking
(define-public (claim-rewards)
    (let
        (
            (sender tx-sender)
            (stake-info (unwrap! (get-stake sender) err-not-staked))
            (rewards (calculate-rewards sender))
        )
        (asserts! (> rewards u0) err-invalid-amount)

        ;; Transfer rewards
        (try! (as-contract (ft-transfer? qmint-token rewards tx-sender sender)))

        ;; Reset rewards counter
        (map-set stakes sender (merge stake-info {rewards-accumulated: u0}))

        (ok rewards)
    )
)

;; Record a quantum breakthrough event (oracle only)
(define-public (record-breakthrough
    (category uint)
    (impact-score uint)
    (description (string-ascii 256))
    (researcher (optional principal)))
    (let
        (
            (breakthrough-id (+ (var-get breakthrough-count) u1))
        )
        (asserts! (is-authorized-oracle tx-sender) err-not-authorized)
        (asserts! (and (>= category u1) (<= category u5)) err-invalid-metric)

        ;; Store breakthrough
        (map-set breakthroughs breakthrough-id {
            category: category,
            impact-score: impact-score,
            timestamp: stacks-block-height,
            description: description,
            researcher: researcher
        })

        ;; Update breakthrough count
        (var-set breakthrough-count breakthrough-id)

        ;; Update quantum index based on impact
        (var-set base-quantum-index
            (+ (var-get base-quantum-index)
               (/ (* impact-score u1000) u100))) ;; 10x multiplier on impact

        (ok breakthrough-id)
    )
)

;; Update quantum metrics (oracle only)
(define-public (update-quantum-metric
    (metric-name (string-ascii 64))
    (value uint))
    (begin
        (asserts! (is-authorized-oracle tx-sender) err-not-authorized)
        (asserts! (> value u0) err-invalid-amount)

        (map-set quantum-metrics metric-name {
            value: value,
            last-updated: stacks-block-height,
            validator: tx-sender
        })

        (ok true)
    )
)

;; Add authorized oracle
(define-public (add-oracle (oracle principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set authorized-oracles oracle true)
        (ok true)
    )
)

;; Remove oracle authorization
(define-public (remove-oracle (oracle principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-delete authorized-oracles oracle)
        (ok true)
    )
)

;; Toggle protocol enabled state
(define-public (set-protocol-enabled (enabled bool))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set protocol-enabled enabled)
        (ok true)
    )
)

;; read only functions
;;

;; Get token balance
(define-read-only (get-balance (account principal))
    (ok (ft-get-balance qmint-token account))
)

;; Get total supply
(define-read-only (get-total-supply)
    (ok (ft-get-supply qmint-token))
)

;; Get token name
(define-read-only (get-name)
    (ok "QuantumMint")
)

;; Get token symbol
(define-read-only (get-symbol)
    (ok "QMINT")
)

;; Get token decimals
(define-read-only (get-decimals)
    (ok u6)
)

;; Get user's stake information
(define-read-only (get-stake (user principal))
    (map-get? stakes user)
)

;; Get total staked across protocol
(define-read-only (get-total-staked)
    (ok (var-get total-staked))
)

;; Get breakthrough by ID
(define-read-only (get-breakthrough (breakthrough-id uint))
    (map-get? breakthroughs breakthrough-id)
)

;; Get total breakthrough count
(define-read-only (get-breakthrough-count)
    (ok (var-get breakthrough-count))
)

;; Get quantum metric
(define-read-only (get-quantum-metric (metric-name (string-ascii 64)))
    (map-get? quantum-metrics metric-name)
)

;; Check if address is authorized oracle
(define-read-only (is-authorized-oracle (oracle principal))
    (default-to false (map-get? authorized-oracles oracle))
)

;; Get current quantum index
(define-read-only (get-quantum-index)
    (ok (var-get base-quantum-index))
)

;; Get protocol status
(define-read-only (get-protocol-enabled)
    (ok (var-get protocol-enabled))
)

;; Calculate rewards for a staker
(define-read-only (calculate-rewards (staker principal))
    (match (get-stake staker)
        stake-info
        (let
            (
                (staked-amount (get amount stake-info))
                (blocks-staked (- stacks-block-height (get staked-at stake-info)))
                (base-rewards (/ (* staked-amount blocks-staked stake-reward-multiplier) u1000000))
                (quantum-boost (/ (* base-rewards (var-get base-quantum-index)) u1000000))
            )
            quantum-boost
        )
        u0
    )
)

;; Get contract owner
(define-read-only (get-contract-owner)
    (ok contract-owner)
)

;; private functions
;;

;; Calculate user's exposure multiplier based on stake duration and breakthroughs
(define-private (calculate-exposure-multiplier (user principal))
    (match (get-stake user)
        stake-info
        (let
            (
                (blocks-staked (- stacks-block-height (get staked-at stake-info)))
                (time-multiplier (/ blocks-staked u144)) ;; +1 per day
                (breakthrough-multiplier (var-get breakthrough-count))
            )
            (+ u100 time-multiplier breakthrough-multiplier)
        )
        u100
    )
)
