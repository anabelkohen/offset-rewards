;; title: offset-rewards
;; version: 1.0.0
;; summary: A smart contract for distributing token rewards based on carbon offset contributions
;; description: This contract allows users to register carbon offset contributions and receive
;; proportional token rewards. The contract owner can add offset records and set reward rates.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-claimed (err u102))
(define-constant err-insufficient-balance (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-zero-amount (err u105))

;; data vars
;;
(define-data-var reward-rate uint u10) ;; 10 tokens per kg of CO2 offset
(define-data-var total-offsets uint u0) ;; Total kg of CO2 offset across all users
(define-data-var total-rewards-distributed uint u0) ;; Total rewards distributed

;; data maps
;;
;; Track user offset contributions (in kg of CO2)
(define-map user-offsets principal uint)

;; Track rewards earned by each user
(define-map user-rewards principal uint)

;; Track claimed rewards by each user
(define-map claimed-rewards principal uint)

;; Track individual offset records
(define-map offset-records
    { user: principal, offset-id: uint }
    { amount: uint, timestamp: uint, verified: bool }
)

;; Track the number of offset records per user
(define-map user-offset-count principal uint)

;; public functions
;;

;; Register a new carbon offset contribution
(define-public (register-offset (amount uint))
    (let
        (
            (user tx-sender)
            (current-offsets (default-to u0 (map-get? user-offsets user)))
            (current-count (default-to u0 (map-get? user-offset-count user)))
            (rewards-to-add (* amount (var-get reward-rate)))
            (current-rewards (default-to u0 (map-get? user-rewards user)))
        )
        (asserts! (> amount u0) err-zero-amount)

        ;; Update user's total offsets
        (map-set user-offsets user (+ current-offsets amount))

        ;; Create offset record
        (map-set offset-records
            { user: user, offset-id: current-count }
            { amount: amount, timestamp: stacks-block-height, verified: false }
        )

        ;; Update offset count
        (map-set user-offset-count user (+ current-count u1))

        ;; Calculate and add rewards
        (map-set user-rewards user (+ current-rewards rewards-to-add))

        ;; Update total offsets
        (var-set total-offsets (+ (var-get total-offsets) amount))

        (ok { offset-id: current-count, rewards-earned: rewards-to-add })
    )
)

;; Claim accumulated rewards
(define-public (claim-rewards)
    (let
        (
            (user tx-sender)
            (total-rewards (default-to u0 (map-get? user-rewards user)))
            (already-claimed (default-to u0 (map-get? claimed-rewards user)))
            (available-rewards (- total-rewards already-claimed))
        )
        (asserts! (> available-rewards u0) err-insufficient-balance)

        ;; Update claimed rewards
        (map-set claimed-rewards user total-rewards)

        ;; Update total rewards distributed
        (var-set total-rewards-distributed
            (+ (var-get total-rewards-distributed) available-rewards))

        (ok available-rewards)
    )
)

;; Admin function to verify an offset record
(define-public (verify-offset (user principal) (offset-id uint))
    (let
        (
            (record (unwrap! (map-get? offset-records { user: user, offset-id: offset-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)

        ;; Update the record to verified
        (map-set offset-records
            { user: user, offset-id: offset-id }
            (merge record { verified: true })
        )

        (ok true)
    )
)

;; Admin function to update reward rate
(define-public (set-reward-rate (new-rate uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (> new-rate u0) err-zero-amount)
        (var-set reward-rate new-rate)
        (ok new-rate)
    )
)

;; read only functions
;;

;; Get user's total offset contributions
(define-read-only (get-user-offsets (user principal))
    (ok (default-to u0 (map-get? user-offsets user)))
)

;; Get user's total rewards earned
(define-read-only (get-user-rewards (user principal))
    (ok (default-to u0 (map-get? user-rewards user)))
)

;; Get user's claimed rewards
(define-read-only (get-claimed-rewards (user principal))
    (ok (default-to u0 (map-get? claimed-rewards user)))
)

;; Get user's available rewards to claim
(define-read-only (get-available-rewards (user principal))
    (let
        (
            (total-rewards (default-to u0 (map-get? user-rewards user)))
            (already-claimed (default-to u0 (map-get? claimed-rewards user)))
        )
        (ok (- total-rewards already-claimed))
    )
)

;; Get specific offset record
(define-read-only (get-offset-record (user principal) (offset-id uint))
    (ok (map-get? offset-records { user: user, offset-id: offset-id }))
)

;; Get user's offset count
(define-read-only (get-user-offset-count (user principal))
    (ok (default-to u0 (map-get? user-offset-count user)))
)

;; Get current reward rate
(define-read-only (get-reward-rate)
    (ok (var-get reward-rate))
)

;; Get total offsets registered in the system
(define-read-only (get-total-offsets)
    (ok (var-get total-offsets))
)

;; Get total rewards distributed
(define-read-only (get-total-rewards-distributed)
    (ok (var-get total-rewards-distributed))
)

;; Get contract owner
(define-read-only (get-contract-owner)
    (ok contract-owner)
)

;; private functions
;;
