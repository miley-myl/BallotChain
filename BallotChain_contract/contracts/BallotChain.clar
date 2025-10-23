;; title: BallotChain
;; version: 1.0.0
;; summary: Smart contract framework for public referendum execution
;; description: A decentralized voting system that allows creation of referendums,
;; voting, and transparent result tracking on the Stacks blockchain.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-voted (err u102))
(define-constant err-referendum-closed (err u103))
(define-constant err-referendum-active (err u104))
(define-constant err-invalid-option (err u105))
(define-constant err-unauthorized (err u106))

;; Data Variables
(define-data-var referendum-counter uint u0)

;; Data Maps
;; Store referendum details
(define-map referendums
    { referendum-id: uint }
    {
        title: (string-utf8 256),
        description: (string-utf8 1024),
        creator: principal,
        start-block: uint,
        end-block: uint,
        is-active: bool,
        total-votes: uint,
        option-count: uint
    }
)

;; Store vote options for each referendum
(define-map referendum-options
    { referendum-id: uint, option-id: uint }
    {
        option-text: (string-utf8 256),
        vote-count: uint
    }
)

;; Track who has voted in each referendum
(define-map voter-records
    { referendum-id: uint, voter: principal }
    {
        option-id: uint,
        voted-at-block: uint
    }
)

;; Public Functions

;; Create a new referendum
(define-public (create-referendum
    (title (string-utf8 256))
    (description (string-utf8 1024))
    (duration-blocks uint)
    (option-texts (list 10 (string-utf8 256))))
    (let
        (
            (referendum-id (+ (var-get referendum-counter) u1))
            (start-block stacks-block-height)
            (end-block (+ stacks-block-height duration-blocks))
            (option-count (len option-texts))
        )
        ;; Create the referendum
        (map-set referendums
            { referendum-id: referendum-id }
            {
                title: title,
                description: description,
                creator: tx-sender,
                start-block: start-block,
                end-block: end-block,
                is-active: true,
                total-votes: u0,
                option-count: option-count
            }
        )

        ;; Initialize vote options
        (map initialize-option
            option-texts
            (list u0 u1 u2 u3 u4 u5 u6 u7 u8 u9))

        ;; Update counter
        (var-set referendum-counter referendum-id)

        (ok referendum-id)
    )
)

;; Cast a vote
(define-public (cast-vote (referendum-id uint) (option-id uint))
    (let
        (
            (referendum (unwrap! (map-get? referendums { referendum-id: referendum-id }) err-not-found))
            (option (unwrap! (map-get? referendum-options { referendum-id: referendum-id, option-id: option-id }) err-invalid-option))
            (has-voted (map-get? voter-records { referendum-id: referendum-id, voter: tx-sender }))
        )
        ;; Check if referendum is active
        (asserts! (get is-active referendum) err-referendum-closed)

        ;; Check if voting period is valid
        (asserts! (>= stacks-block-height (get start-block referendum)) err-referendum-closed)
        (asserts! (<= stacks-block-height (get end-block referendum)) err-referendum-closed)

        ;; Check if user hasn't voted yet
        (asserts! (is-none has-voted) err-already-voted)

        ;; Check if option is valid
        (asserts! (< option-id (get option-count referendum)) err-invalid-option)

        ;; Record the vote
        (map-set voter-records
            { referendum-id: referendum-id, voter: tx-sender }
            {
                option-id: option-id,
                voted-at-block: stacks-block-height
            }
        )

        ;; Update option vote count
        (map-set referendum-options
            { referendum-id: referendum-id, option-id: option-id }
            (merge option { vote-count: (+ (get vote-count option) u1) })
        )

        ;; Update total votes
        (map-set referendums
            { referendum-id: referendum-id }
            (merge referendum { total-votes: (+ (get total-votes referendum) u1) })
        )

        (ok true)
    )
)

;; Close a referendum (only creator can close)
(define-public (close-referendum (referendum-id uint))
    (let
        (
            (referendum (unwrap! (map-get? referendums { referendum-id: referendum-id }) err-not-found))
        )
        ;; Check if caller is the creator
        (asserts! (is-eq tx-sender (get creator referendum)) err-unauthorized)

        ;; Check if referendum is still active
        (asserts! (get is-active referendum) err-referendum-closed)

        ;; Close the referendum
        (map-set referendums
            { referendum-id: referendum-id }
            (merge referendum { is-active: false })
        )

        (ok true)
    )
)

;; Read-only Functions

;; Get referendum details
(define-read-only (get-referendum (referendum-id uint))
    (ok (map-get? referendums { referendum-id: referendum-id }))
)

;; Get option details
(define-read-only (get-option (referendum-id uint) (option-id uint))
    (ok (map-get? referendum-options { referendum-id: referendum-id, option-id: option-id }))
)

;; Check if a user has voted
(define-read-only (has-user-voted (referendum-id uint) (voter principal))
    (ok (is-some (map-get? voter-records { referendum-id: referendum-id, voter: voter })))
)

;; Get user's vote
(define-read-only (get-user-vote (referendum-id uint) (voter principal))
    (ok (map-get? voter-records { referendum-id: referendum-id, voter: voter }))
)

;; Get total referendum count
(define-read-only (get-referendum-count)
    (ok (var-get referendum-counter))
)

;; Check if referendum is active and within voting period
(define-read-only (is-referendum-open (referendum-id uint))
    (match (map-get? referendums { referendum-id: referendum-id })
        referendum (ok (and
            (get is-active referendum)
            (>= stacks-block-height (get start-block referendum))
            (<= stacks-block-height (get end-block referendum))
        ))
        (ok false)
    )
)

;; Get referendum results summary
(define-read-only (get-results (referendum-id uint))
    (match (map-get? referendums { referendum-id: referendum-id })
        referendum (ok {
            referendum-id: referendum-id,
            title: (get title referendum),
            total-votes: (get total-votes referendum),
            is-active: (get is-active referendum),
            end-block: (get end-block referendum)
        })
        err-not-found
    )
)

;; Private Functions

;; Helper function to initialize options (used during referendum creation)
(define-private (initialize-option (option-text (string-utf8 256)) (index uint))
    (let
        ((referendum-id (var-get referendum-counter)))
        (map-set referendum-options
            { referendum-id: (+ referendum-id u1), option-id: index }
            {
                option-text: option-text,
                vote-count: u0
            }
        )
        index
    )
)
