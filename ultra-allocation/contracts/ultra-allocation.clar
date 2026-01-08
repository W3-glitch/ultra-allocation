;; UltraAllocation - DAO Governance Platform
;; Simplified implementation with core features

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-voted (err u102))
(define-constant err-proposal-closed (err u103))
(define-constant err-insufficient-reputation (err u104))
(define-constant err-invalid-amount (err u105))

;; Data Variables
(define-data-var proposal-count uint u0)
(define-data-var min-reputation-to-propose uint u10)

;; Data Maps
(define-map proposals
  { proposal-id: uint }
  {
    proposer: principal,
    title: (string-ascii 100),
    amount: uint,
    recipient: principal,
    votes-for: uint,
    votes-against: uint,
    status: (string-ascii 20),
    created-at: uint,
    ends-at: uint
  }
)

(define-map member-reputation
  { member: principal }
  { reputation: uint }
)

(define-map votes
  { proposal-id: uint, voter: principal }
  { vote-weight: uint, vote-for: bool }
)

(define-map member-votes-count
  { proposal-id: uint, voter: principal }
  { has-voted: bool }
)

;; Read-only functions
(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals { proposal-id: proposal-id })
)

(define-read-only (get-reputation (member principal))
  (default-to 
    { reputation: u1 }
    (map-get? member-reputation { member: member })
  )
)

(define-read-only (has-voted (proposal-id uint) (voter principal))
  (default-to 
    false
    (get has-voted (map-get? member-votes-count { proposal-id: proposal-id, voter: voter }))
  )
)

(define-read-only (get-proposal-count)
  (ok (var-get proposal-count))
)

(define-read-only (calculate-vote-weight (voter principal))
  (let
    (
      (rep (get reputation (get-reputation voter)))
    )
    ;; Simple quadratic-like weighting: square root approximation
    (if (<= rep u1)
      u1
      (if (<= rep u4)
        u2
        (if (<= rep u9)
          u3
          (if (<= rep u16)
            u4
            u5
          )
        )
      )
    )
  )
)

;; Public functions
(define-public (create-proposal 
  (title (string-ascii 100))
  (amount uint)
  (recipient principal)
  (duration uint)
)
  (let
    (
      (proposer-rep (get reputation (get-reputation tx-sender)))
      (new-proposal-id (+ (var-get proposal-count) u1))
      (current-height block-height)
    )
    (asserts! (>= proposer-rep (var-get min-reputation-to-propose)) err-insufficient-reputation)
    (asserts! (> amount u0) err-invalid-amount)
    
    (map-set proposals
      { proposal-id: new-proposal-id }
      {
        proposer: tx-sender,
        title: title,
        amount: amount,
        recipient: recipient,
        votes-for: u0,
        votes-against: u0,
        status: "active",
        created-at: current-height,
        ends-at: (+ current-height duration)
      }
    )
    
    (var-set proposal-count new-proposal-id)
    (ok new-proposal-id)
  )
)

(define-public (vote (proposal-id uint) (vote-for bool))
  (let
    (
      (proposal (unwrap! (get-proposal proposal-id) err-not-found))
      (voter-weight (calculate-vote-weight tx-sender))
      (current-height block-height)
    )
    (asserts! (not (has-voted proposal-id tx-sender)) err-already-voted)
    (asserts! (is-eq (get status proposal) "active") err-proposal-closed)
    (asserts! (<= current-height (get ends-at proposal)) err-proposal-closed)
    
    ;; Record vote
    (map-set votes
      { proposal-id: proposal-id, voter: tx-sender }
      { vote-weight: voter-weight, vote-for: vote-for }
    )
    
    (map-set member-votes-count
      { proposal-id: proposal-id, voter: tx-sender }
      { has-voted: true }
    )
    
    ;; Update vote counts
    (map-set proposals
      { proposal-id: proposal-id }
      (merge proposal {
        votes-for: (if vote-for 
          (+ (get votes-for proposal) voter-weight)
          (get votes-for proposal)
        ),
        votes-against: (if vote-for
          (get votes-against proposal)
          (+ (get votes-against proposal) voter-weight)
        )
      })
    )
    
    (ok true)
  )
)

(define-public (finalize-proposal (proposal-id uint))
  (let
    (
      (proposal (unwrap! (get-proposal proposal-id) err-not-found))
      (current-height block-height)
      (total-votes (+ (get votes-for proposal) (get votes-against proposal)))
    )
    (asserts! (is-eq (get status proposal) "active") err-proposal-closed)
    (asserts! (> current-height (get ends-at proposal)) err-proposal-closed)
    
    ;; Determine outcome
    (let
      (
        (passed (> (get votes-for proposal) (get votes-against proposal)))
        (new-status (if passed "passed" "rejected"))
      )
      (map-set proposals
        { proposal-id: proposal-id }
        (merge proposal { status: new-status })
      )
      
      ;; Award reputation to proposer if passed
      (if passed
        (add-reputation (get proposer proposal) u5)
        (ok true)
      )
    )
  )
)

(define-public (add-reputation (member principal) (amount uint))
  (let
    (
      (current-rep (get reputation (get-reputation member)))
    )
    (ok (map-set member-reputation
      { member: member }
      { reputation: (+ current-rep amount) }
    ))
  )
)

(define-public (initialize-member (member principal))
  (ok (map-set member-reputation
    { member: member }
    { reputation: u1 }
  ))
)

;; Admin functions
(define-public (set-min-reputation (new-min uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (var-set min-reputation-to-propose new-min))
  )
)
