;; title: ResearchGrants
;; version: 1.0.0
;; summary: Decentralized funding platform for environmental research projects
;; description: Features proposal submission, community voting, and milestone-based fund release with impact tracking

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-voted (err u103))
(define-constant err-voting-closed (err u104))
(define-constant err-insufficient-funds (err u105))
(define-constant err-invalid-milestone (err u106))
(define-constant err-milestone-not-completed (err u107))
(define-constant err-already-exists (err u108))
(define-constant err-invalid-amount (err u109))
(define-constant err-proposal-not-approved (err u110))

;; Voting thresholds
(define-constant voting-period u1440) ;; ~10 days in blocks (assuming 10 min blocks)
(define-constant approval-threshold u60) ;; 60% approval needed

;; Data Variables
(define-data-var proposal-nonce uint u0)
(define-data-var milestone-nonce uint u0)

;; Data Maps

;; Proposal structure
(define-map proposals
    { proposal-id: uint }
    {
        proposer: principal,
        title: (string-ascii 100),
        description: (string-ascii 500),
        funding-goal: uint,
        funds-raised: uint,
        voting-end-height: uint,
        votes-for: uint,
        votes-against: uint,
        status: (string-ascii 20), ;; "active", "approved", "rejected", "funded", "completed"
        created-at: uint
    }
)

;; Track votes per proposal per voter
(define-map votes
    { proposal-id: uint, voter: principal }
    { vote: bool } ;; true = for, false = against
)

;; Milestone structure
(define-map milestones
    { milestone-id: uint }
    {
        proposal-id: uint,
        description: (string-ascii 300),
        funding-amount: uint,
        is-completed: bool,
        completion-proof: (string-ascii 200),
        impact-metrics: (string-ascii 200),
        completed-at: uint
    }
)

;; Track milestones per proposal
(define-map proposal-milestones
    { proposal-id: uint }
    { milestone-ids: (list 10 uint) }
)

;; Contributions tracking
(define-map contributions
    { proposal-id: uint, contributor: principal }
    { amount: uint }
)

;; Public Functions

;; Submit a new research proposal
(define-public (submit-proposal (title (string-ascii 100))
                                (description (string-ascii 500))
                                (funding-goal uint))
    (let
        (
            (proposal-id (+ (var-get proposal-nonce) u1))
            (voting-end (+ stacks-block-height voting-period))
        )
        (asserts! (> funding-goal u0) err-invalid-amount)

        (map-set proposals
            { proposal-id: proposal-id }
            {
                proposer: tx-sender,
                title: title,
                description: description,
                funding-goal: funding-goal,
                funds-raised: u0,
                voting-end-height: voting-end,
                votes-for: u0,
                votes-against: u0,
                status: "active",
                created-at: stacks-block-height
            }
        )

        (var-set proposal-nonce proposal-id)
        (ok proposal-id)
    )
)

;; Vote on a proposal
(define-public (vote-on-proposal (proposal-id uint) (vote-for bool))
    (let
        (
            (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
            (existing-vote (map-get? votes { proposal-id: proposal-id, voter: tx-sender }))
        )
        ;; Check if voting is still open
        (asserts! (<= stacks-block-height (get voting-end-height proposal)) err-voting-closed)

        ;; Check if user hasn't voted yet
        (asserts! (is-none existing-vote) err-already-voted)

        ;; Record the vote
        (map-set votes
            { proposal-id: proposal-id, voter: tx-sender }
            { vote: vote-for }
        )

        ;; Update vote counts
        (if vote-for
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

;; Finalize voting and determine approval
(define-public (finalize-voting (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
            (total-votes (+ (get votes-for proposal) (get votes-against proposal)))
            (approval-rate (if (> total-votes u0)
                              (/ (* (get votes-for proposal) u100) total-votes)
                              u0))
        )
        ;; Check if voting period has ended
        (asserts! (> stacks-block-height (get voting-end-height proposal)) err-voting-closed)

        ;; Update proposal status based on voting results
        (if (>= approval-rate approval-threshold)
            (begin
                (map-set proposals
                    { proposal-id: proposal-id }
                    (merge proposal { status: "approved" })
                )
                (ok "approved")
            )
            (begin
                (map-set proposals
                    { proposal-id: proposal-id }
                    (merge proposal { status: "rejected" })
                )
                (ok "rejected")
            )
        )
    )
)

;; Contribute funds to an approved proposal
(define-public (contribute-to-proposal (proposal-id uint) (amount uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
            (current-contribution (default-to { amount: u0 }
                                   (map-get? contributions { proposal-id: proposal-id, contributor: tx-sender })))
        )
        ;; Check if proposal is approved
        (asserts! (is-eq (get status proposal) "approved") err-proposal-not-approved)

        ;; Check if funding goal not yet reached
        (asserts! (< (get funds-raised proposal) (get funding-goal proposal)) err-invalid-amount)

        ;; Transfer STX to contract
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))

        ;; Update contribution record
        (map-set contributions
            { proposal-id: proposal-id, contributor: tx-sender }
            { amount: (+ (get amount current-contribution) amount) }
        )

        ;; Update proposal funds raised
        (let ((new-funds-raised (+ (get funds-raised proposal) amount)))
            (map-set proposals
                { proposal-id: proposal-id }
                (merge proposal {
                    funds-raised: new-funds-raised,
                    status: (if (>= new-funds-raised (get funding-goal proposal)) "funded" "approved")
                })
            )
        )

        (ok true)
    )
)

;; Add a milestone to a proposal (only proposer can add)
(define-public (add-milestone (proposal-id uint)
                              (description (string-ascii 300))
                              (funding-amount uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
            (milestone-id (+ (var-get milestone-nonce) u1))
            (current-milestones (default-to { milestone-ids: (list) }
                                (map-get? proposal-milestones { proposal-id: proposal-id })))
        )
        ;; Only proposer can add milestones
        (asserts! (is-eq tx-sender (get proposer proposal)) err-unauthorized)

        ;; Create milestone
        (map-set milestones
            { milestone-id: milestone-id }
            {
                proposal-id: proposal-id,
                description: description,
                funding-amount: funding-amount,
                is-completed: false,
                completion-proof: "",
                impact-metrics: "",
                completed-at: u0
            }
        )

        ;; Add to proposal milestones list
        (map-set proposal-milestones
            { proposal-id: proposal-id }
            { milestone-ids: (unwrap! (as-max-len? (append (get milestone-ids current-milestones) milestone-id) u10)
                             err-invalid-milestone) }
        )

        (var-set milestone-nonce milestone-id)
        (ok milestone-id)
    )
)

;; Complete a milestone and release funds
(define-public (complete-milestone (milestone-id uint)
                                  (completion-proof (string-ascii 200))
                                  (impact-metrics (string-ascii 200)))
    (let
        (
            (milestone (unwrap! (map-get? milestones { milestone-id: milestone-id }) err-not-found))
            (proposal (unwrap! (map-get? proposals { proposal-id: (get proposal-id milestone) }) err-not-found))
        )
        ;; Only proposer can complete milestones
        (asserts! (is-eq tx-sender (get proposer proposal)) err-unauthorized)

        ;; Check if milestone is not already completed
        (asserts! (not (get is-completed milestone)) err-already-exists)

        ;; Check if proposal is funded
        (asserts! (is-eq (get status proposal) "funded") err-insufficient-funds)

        ;; Update milestone
        (map-set milestones
            { milestone-id: milestone-id }
            (merge milestone {
                is-completed: true,
                completion-proof: completion-proof,
                impact-metrics: impact-metrics,
                completed-at: stacks-block-height
            })
        )

        ;; Release funds to proposer
        (try! (as-contract (stx-transfer? (get funding-amount milestone) tx-sender (get proposer proposal))))

        (ok true)
    )
)

;; Read-only functions

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
    (ok (map-get? proposals { proposal-id: proposal-id }))
)

;; Get milestone details
(define-read-only (get-milestone (milestone-id uint))
    (ok (map-get? milestones { milestone-id: milestone-id }))
)

;; Get proposal milestones
(define-read-only (get-proposal-milestones (proposal-id uint))
    (ok (map-get? proposal-milestones { proposal-id: proposal-id }))
)

;; Get user's vote on a proposal
(define-read-only (get-vote (proposal-id uint) (voter principal))
    (ok (map-get? votes { proposal-id: proposal-id, voter: voter }))
)

;; Get contribution amount
(define-read-only (get-contribution (proposal-id uint) (contributor principal))
    (ok (map-get? contributions { proposal-id: proposal-id, contributor: contributor }))
)

;; Get current proposal nonce
(define-read-only (get-proposal-count)
    (ok (var-get proposal-nonce))
)

;; Get current milestone nonce
(define-read-only (get-milestone-count)
    (ok (var-get milestone-nonce))
)

;; Check if proposal is approved
(define-read-only (is-proposal-approved (proposal-id uint))
    (match (map-get? proposals { proposal-id: proposal-id })
        proposal (ok (or (is-eq (get status proposal) "approved")
                        (is-eq (get status proposal) "funded")
                        (is-eq (get status proposal) "completed")))
        (ok false)
    )
)
