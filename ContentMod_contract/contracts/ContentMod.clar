
;; ContentMod - Community Content Moderation Voting System
;; A decentralized voting system for community-driven content moderation decisions

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-voted (err u102))
(define-constant err-voting-closed (err u103))
(define-constant err-invalid-vote (err u104))
(define-constant err-unauthorized (err u105))

;; Voting duration in blocks (approximately 7 days at 10 minutes per block)
(define-constant voting-duration u1008)

;; Data Variables
(define-data-var next-proposal-id uint u0)

;; Data Maps
;; Proposals for content moderation
(define-map proposals
  { proposal-id: uint }
  {
    content-hash: (string-ascii 64),
    description: (string-utf8 256),
    proposer: principal,
    created-at: uint,
    ends-at: uint,
    votes-for: uint,
    votes-against: uint,
    executed: bool
  }
)

;; Track user votes to prevent double voting
(define-map votes
  { proposal-id: uint, voter: principal }
  { vote: bool, voted-at: uint }
)

;; Moderator privileges
(define-map moderators
  { user: principal }
  { is-moderator: bool, added-at: uint }
)

;; Public Functions

;; Initialize contract with owner as first moderator
(define-public (initialize)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set moderators { user: contract-owner } { is-moderator: true, added-at: block-height })
    (ok true)
  )
)

;; Add a new moderator (only owner)
(define-public (add-moderator (user principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set moderators { user: user } { is-moderator: true, added-at: block-height })
    (ok true)
  )
)

;; Remove a moderator (only owner)
(define-public (remove-moderator (user principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-delete moderators { user: user })
    (ok true)
  )
)

;; Create a new moderation proposal
(define-public (create-proposal (content-hash (string-ascii 64)) (description (string-utf8 256)))
  (let
    (
      (proposal-id (var-get next-proposal-id))
      (ends-at (+ block-height voting-duration))
    )
    ;; Only moderators can create proposals
    (asserts! (default-to false (get is-moderator (map-get? moderators { user: tx-sender }))) err-unauthorized)
    
    ;; Create the proposal
    (map-set proposals
      { proposal-id: proposal-id }
      {
        content-hash: content-hash,
        description: description,
        proposer: tx-sender,
        created-at: block-height,
        ends-at: ends-at,
        votes-for: u0,
        votes-against: u0,
        executed: false
      }
    )
    
    ;; Increment proposal counter
    (var-set next-proposal-id (+ proposal-id u1))
    
    (ok proposal-id)
  )
)

;; Vote on a proposal (true = for removal, false = against removal)
(define-public (vote (proposal-id uint) (support bool))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
      (existing-vote (map-get? votes { proposal-id: proposal-id, voter: tx-sender }))
    )
    ;; Check if proposal exists and voting is still open
    (asserts! (< block-height (get ends-at proposal)) err-voting-closed)
    
    ;; Check if user hasn't voted yet
    (asserts! (is-none existing-vote) err-already-voted)
    
    ;; Record the vote
    (map-set votes 
      { proposal-id: proposal-id, voter: tx-sender }
      { vote: support, voted-at: block-height }
    )
    
    ;; Update proposal vote counts
    (if support
      (map-set proposals
        { proposal-id: proposal-id }
        (merge proposal { votes-for: (+ (get votes-for proposal) u1) })
      )
      (map-set proposals
        { proposal-id: proposal-id }
        (merge proposal { votes-against: (+ (get votes-against proposal) u1) })
      )
    )
    
    (ok true)
  )
)

;; Execute a proposal if voting has ended and it passed
(define-public (execute-proposal (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
    )
    ;; Check if voting has ended
    (asserts! (>= block-height (get ends-at proposal)) err-voting-closed)
    
    ;; Check if not already executed
    (asserts! (not (get executed proposal)) err-invalid-vote)
    
    ;; Mark as executed
    (map-set proposals
      { proposal-id: proposal-id }
      (merge proposal { executed: true })
    )
    
    ;; Return whether the proposal passed
    (ok (> (get votes-for proposal) (get votes-against proposal)))
  )
)

;; Read-only Functions

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals { proposal-id: proposal-id })
)

;; Get vote details for a specific voter and proposal
(define-read-only (get-vote (proposal-id uint) (voter principal))
  (map-get? votes { proposal-id: proposal-id, voter: voter })
)

;; Check if user is a moderator
(define-read-only (is-moderator (user principal))
  (default-to false (get is-moderator (map-get? moderators { user: user })))
)

;; Get current proposal ID counter
(define-read-only (get-next-proposal-id)
  (var-get next-proposal-id)
)

;; Check if proposal has passed (can only be called after voting ends)
(define-read-only (has-proposal-passed (proposal-id uint))
  (match (map-get? proposals { proposal-id: proposal-id })
    proposal
    (if (>= block-height (get ends-at proposal))
      (some (> (get votes-for proposal) (get votes-against proposal)))
      none
    )
    none
  )
)

;; Get proposal vote summary
(define-read-only (get-proposal-summary (proposal-id uint))
  (match (map-get? proposals { proposal-id: proposal-id })
    proposal
    (some {
      votes-for: (get votes-for proposal),
      votes-against: (get votes-against proposal),
      total-votes: (+ (get votes-for proposal) (get votes-against proposal)),
      ends-at: (get ends-at proposal),
      is-active: (< block-height (get ends-at proposal)),
      executed: (get executed proposal)
    })
    none
  )
)
