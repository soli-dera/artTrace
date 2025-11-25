;; title: artTrace
;; version: 1.0.0
;; summary: Creates non-fungible certificates of authenticity for physical art
;; description: Tracks immutable ownership history and links to synthetic insurance derivatives

;; traits
;; Define SIP-009 NFT trait locally for compatibility
(define-trait nft-trait
    (
        ;; Last token ID, limited to uint range
        (get-last-token-id () (response uint uint))

        ;; URI for metadata associated with the token
        (get-token-uri (uint) (response (optional (string-ascii 256)) uint))

        ;; Owner of a given token identifier
        (get-owner (uint) (response (optional principal) uint))

        ;; Transfer from the sender to a new principal
        (transfer (uint principal principal) (response bool uint))
    )
)

;; Note: Contract implements nft-trait interface above

;; token definitions
(define-non-fungible-token art-certificate uint)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-token-exists (err u102))
(define-constant err-token-not-found (err u103))
(define-constant err-invalid-metadata (err u104))
(define-constant err-unauthorized (err u105))
(define-constant err-invalid-insurance (err u106))

;; data vars
(define-data-var last-token-id uint u0)

;; data maps
;; Store comprehensive art metadata
(define-map art-metadata
    uint
    {
        artist: (string-ascii 100),
        title: (string-ascii 200),
        creation-date: uint,
        description: (string-utf8 500),
        physical-id: (string-ascii 100),
        metadata-uri: (string-ascii 256),
        certification-date: uint,
        certifier: principal
    }
)

;; Track complete ownership history (immutable)
(define-map ownership-history
    { token-id: uint, transfer-index: uint }
    {
        from: principal,
        to: principal,
        timestamp: uint,
        block-height: uint
    }
)

;; Track transfer count per token
(define-map transfer-count uint uint)

;; Link to synthetic insurance derivatives
(define-map insurance-derivatives
    uint
    {
        policy-id: (string-ascii 100),
        insurer: principal,
        coverage-amount: uint,
        premium: uint,
        expiry-block: uint,
        active: bool
    }
)

;; Authorized certifiers (museums, galleries, experts)
(define-map authorized-certifiers principal bool)

;; Provenance notes (additional historical context)
(define-map provenance-notes
    { token-id: uint, note-index: uint }
    {
        note: (string-utf8 500),
        author: principal,
        timestamp: uint
    }
)

(define-map provenance-note-count uint uint)

;; public functions

;; NFT trait required functions
(define-public (transfer (token-id uint) (sender principal) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender sender) err-not-token-owner)
        (asserts! (is-eq (nft-get-owner? art-certificate token-id) (some sender)) err-not-token-owner)
        (try! (nft-transfer? art-certificate token-id sender recipient))
        (unwrap-panic (record-transfer token-id sender recipient))
        (ok true)
    )
)

(define-read-only (get-last-token-id)
    (ok (var-get last-token-id))
)

(define-read-only (get-token-uri (token-id uint))
    (ok (some (get metadata-uri (unwrap! (map-get? art-metadata token-id) (err u103)))))
)

(define-read-only (get-owner (token-id uint))
    (ok (nft-get-owner? art-certificate token-id))
)

;; Mint new certificate of authenticity
(define-public (mint-certificate
    (artist (string-ascii 100))
    (title (string-ascii 200))
    (creation-date uint)
    (description (string-utf8 500))
    (physical-id (string-ascii 100))
    (metadata-uri (string-ascii 256))
    (recipient principal)
)
    (let
        (
            (token-id (+ (var-get last-token-id) u1))
        )
        ;; Only authorized certifiers can mint
        (asserts! (or (is-eq tx-sender contract-owner) (default-to false (map-get? authorized-certifiers tx-sender))) err-unauthorized)

        ;; Mint NFT
        (try! (nft-mint? art-certificate token-id recipient))

        ;; Store metadata
        (map-set art-metadata token-id {
            artist: artist,
            title: title,
            creation-date: creation-date,
            description: description,
            physical-id: physical-id,
            metadata-uri: metadata-uri,
            certification-date: stacks-block-height,
            certifier: tx-sender
        })

        ;; Initialize transfer count
        (map-set transfer-count token-id u0)

        ;; Initialize provenance note count
        (map-set provenance-note-count token-id u0)

        ;; Record initial ownership
        (map-set ownership-history
            { token-id: token-id, transfer-index: u0 }
            {
                from: tx-sender,
                to: recipient,
                timestamp: stacks-block-height,
                block-height: stacks-block-height
            }
        )

        ;; Update last token id
        (var-set last-token-id token-id)

        (ok token-id)
    )
)

;; Add or update insurance derivative
(define-public (add-insurance
    (token-id uint)
    (policy-id (string-ascii 100))
    (insurer principal)
    (coverage-amount uint)
    (premium uint)
    (expiry-block uint)
)
    (let
        (
            (token-owner (unwrap! (nft-get-owner? art-certificate token-id) err-token-not-found))
        )
        ;; Only token owner can add insurance
        (asserts! (is-eq tx-sender token-owner) err-not-token-owner)

        (map-set insurance-derivatives token-id {
            policy-id: policy-id,
            insurer: insurer,
            coverage-amount: coverage-amount,
            premium: premium,
            expiry-block: expiry-block,
            active: true
        })

        (ok true)
    )
)

;; Update insurance status
(define-public (update-insurance-status (token-id uint) (active bool))
    (let
        (
            (token-owner (unwrap! (nft-get-owner? art-certificate token-id) err-token-not-found))
            (insurance (unwrap! (map-get? insurance-derivatives token-id) err-invalid-insurance))
        )
        ;; Only token owner or insurer can update status
        (asserts! (or (is-eq tx-sender token-owner) (is-eq tx-sender (get insurer insurance))) err-unauthorized)

        (map-set insurance-derivatives token-id
            (merge insurance { active: active })
        )

        (ok true)
    )
)

;; Add provenance note
(define-public (add-provenance-note
    (token-id uint)
    (note (string-utf8 500))
)
    (let
        (
            (token-owner (unwrap! (nft-get-owner? art-certificate token-id) err-token-not-found))
            (note-index (default-to u0 (map-get? provenance-note-count token-id)))
        )
        ;; Only token owner can add notes
        (asserts! (is-eq tx-sender token-owner) err-not-token-owner)

        (map-set provenance-notes
            { token-id: token-id, note-index: note-index }
            {
                note: note,
                author: tx-sender,
                timestamp: stacks-block-height
            }
        )

        (map-set provenance-note-count token-id (+ note-index u1))

        (ok note-index)
    )
)

;; Authorize/deauthorize certifiers
(define-public (set-certifier-authorization (certifier principal) (authorized bool))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set authorized-certifiers certifier authorized)
        (ok true)
    )
)

;; read only functions

;; Get art metadata
(define-read-only (get-art-metadata (token-id uint))
    (ok (map-get? art-metadata token-id))
)

;; Get ownership history entry
(define-read-only (get-ownership-record (token-id uint) (transfer-index uint))
    (ok (map-get? ownership-history { token-id: token-id, transfer-index: transfer-index }))
)

;; Get total transfers for a token
(define-read-only (get-transfer-count (token-id uint))
    (ok (default-to u0 (map-get? transfer-count token-id)))
)

;; Get insurance information
(define-read-only (get-insurance (token-id uint))
    (ok (map-get? insurance-derivatives token-id))
)

;; Check if insurance is active and valid
(define-read-only (is-insurance-valid (token-id uint))
    (match (map-get? insurance-derivatives token-id)
        insurance (ok (and (get active insurance) (> (get expiry-block insurance) stacks-block-height)))
        (ok false)
    )
)

;; Get provenance note
(define-read-only (get-provenance-note (token-id uint) (note-index uint))
    (ok (map-get? provenance-notes { token-id: token-id, note-index: note-index }))
)

;; Get provenance note count
(define-read-only (get-provenance-note-count (token-id uint))
    (ok (default-to u0 (map-get? provenance-note-count token-id)))
)

;; Check if address is authorized certifier
(define-read-only (is-authorized-certifier (certifier principal))
    (ok (default-to false (map-get? authorized-certifiers certifier)))
)

;; Get complete ownership chain
(define-read-only (get-full-ownership-history (token-id uint))
    (ok {
        total-transfers: (default-to u0 (map-get? transfer-count token-id)),
        current-owner: (nft-get-owner? art-certificate token-id)
    })
)

;; private functions

;; Record transfer in immutable history
(define-private (record-transfer (token-id uint) (from principal) (to principal))
    (let
        (
            (current-count (default-to u0 (map-get? transfer-count token-id)))
            (new-count (+ current-count u1))
        )
        (map-set ownership-history
            { token-id: token-id, transfer-index: new-count }
            {
                from: from,
                to: to,
                timestamp: stacks-block-height,
                block-height: stacks-block-height
            }
        )
        (map-set transfer-count token-id new-count)
        (ok true)
    )
)
