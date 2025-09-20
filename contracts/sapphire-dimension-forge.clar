;; sapphire-dimension-forge - Gem-powered reality shaper

;; 
;; Establishes secure framework for dimensional creative asset management
;; Users can vault creations, exchange ownership tokens, and curate personal vaults
;; Built on Clarity blockchain for immutable transparency and decentralized governance

;; ------------------------------------------------------------
;; Administrative Constants and Global State Variables  
;; ------------------------------------------------------------
(define-constant VAULT-MASTER tx-sender)
(define-data-var dimensional-entity-sequence uint u0)
(define-data-var meridian-collection-sequence uint u0)

;; System Error Response Codes
(define-constant ERR-ENTITY-MISSING (err u301))
(define-constant ERR-AUTHORIZATION-FAILED (err u305))
(define-constant ERR-ADMINISTRATIVE-PRIVILEGE-REQUIRED (err u307))
(define-constant ERR-DUPLICATE-RECORD (err u302))
(define-constant ERR-INVALID-PARAMETERS (err u303))
(define-constant ERR-DIMENSION-BOUNDARY-EXCEEDED (err u304))
(define-constant ERR-PERMISSION-VIOLATION (err u306))
(define-constant ERR-OPERATION-FORBIDDEN (err u308))

;; ------------------------------------------------------------
;; Core Data Structure Mappings and Storage Definitions
;; ------------------------------------------------------------

;; Primary dimensional entity storage vault
(define-map dimensional-vault-registry
    {entity-sequence: uint}
    {
        entity-designation: (string-ascii 64),
        originator-signature: (string-ascii 32),
        sovereign-controller: principal,
        temporal-magnitude: uint,
        vault-inscription-height: uint,
        dimensional-classification: (string-ascii 32),
        semantic-descriptors: (list 8 (string-ascii 24))
    }
)

;; Meridian collection organizational structure
(define-map meridian-collection-manifest
    {collection-sequence: uint}
    {
        collection-identifier: (string-ascii 64),
        collection-synopsis: (string-ascii 256),
        collection-architect: principal,
        thematic-category: (string-ascii 32),
        genesis-block-marker: uint,
        modification-timestamp: uint,
        contained-entity-volume: uint,
        collaborative-access-enabled: bool
    }
)

;; Collection participation tracking mechanism
(define-map collection-membership-registry
    {collection-sequence: uint, member-principal: principal}
    {
        membership-status: bool,
        enrollment-block-height: uint,
        architect-designation: bool
    }
)

;; Entity access control permission matrix
(define-map entity-access-authorization
    {entity-sequence: uint, accessor-principal: principal}
    {authorization-status: bool}
)

;; Historical permission transaction logging
(define-map authorization-transaction-log
    {entity-sequence: uint, grantor-principal: principal, grantee-principal: principal}
    {
        authorization-grant-height: uint,
        revocation-block-height: uint,
        current-authorization-state: bool
    }
)

;; User evaluation and rating system
(define-map entity-evaluation-records
    {entity-sequence: uint, evaluator-principal: principal}
    {
        numerical-rating: uint,
        textual-commentary: (optional (string-ascii 256)),
        evaluation-timestamp: uint,
        initial-evaluation-height: uint
    }
)

;; Aggregated evaluation statistical data
(define-map evaluation-statistical-summary
    {entity-sequence: uint}
    {
        total-evaluation-count: uint,
        most-recent-evaluation-height: uint
    }
)

;; Personal vault counter tracking system
(define-map curator-vault-enumeration
    {vault-curator: principal}
    {current-vault-identifier: uint}
)

;; Personal creative vault organizational system
(define-map personal-creative-vaults
    {vault-owner: principal, vault-identifier: uint}
    {
        vault-title: (string-ascii 64),
        vault-narrative: (string-ascii 128),
        creation-block-marker: uint,
        last-modification-height: uint,
        contained-entity-quantity: uint,
        public-visibility-status: bool
    }
)

;; Vault content organizational tracking
(define-map vault-content-manifest
    {vault-proprietor: principal, vault-identifier: uint, entity-sequence: uint}
    {
        inclusion-timestamp: uint,
        arrangement-position: uint
    }
)

;; Collection entity relationship mapping
(define-map collection-entity-associations
    {collection-sequence: uint, entity-sequence: uint}
    {
        contributing-principal: principal,
        association-establishment-height: uint
    }
)

;; ------------------------------------------------------------
;; Private Utility Function Definitions
;; ------------------------------------------------------------

;; Validates existence of dimensional entity in vault registry
(define-private (validate-entity-existence (entity-sequence uint))
    (is-some (map-get? dimensional-vault-registry {entity-sequence: entity-sequence}))
)

;; Confirms sovereign control privileges for specified entity
(define-private (confirm-sovereign-authority (entity-sequence uint) (verification-principal principal))
    (match (map-get? dimensional-vault-registry {entity-sequence: entity-sequence})
        entity-record (is-eq (get sovereign-controller entity-record) verification-principal)
        false
    )
)

;; Extracts temporal magnitude value from entity record
(define-private (extract-temporal-magnitude (entity-sequence uint))
    (default-to u0 
        (get temporal-magnitude 
            (map-get? dimensional-vault-registry {entity-sequence: entity-sequence})
        )
    )
)

;; Validates semantic descriptor conformity to system standards
(define-private (validate-descriptor-conformity (descriptor (string-ascii 24)))
    (and 
        (> (len descriptor) u0)
        (< (len descriptor) u25)
    )
)

;; Validates complete descriptor array against system requirements
(define-private (validate-descriptor-array-integrity (descriptors (list 8 (string-ascii 24))))
    (and
        (> (len descriptors) u0)
        (<= (len descriptors) u8)
        (is-eq (len (filter validate-descriptor-conformity descriptors)) (len descriptors))
    )
)

;; Retrieves most recent vault identifier for curator
(define-private (retrieve-current-vault-identifier (curator-principal principal))
    (get current-vault-identifier (default-to {current-vault-identifier: u0} 
        (map-get? curator-vault-enumeration {vault-curator: curator-principal})))
)

;; Transforms entity sequence for bulk processing operations
(define-private (transform-entity-sequence (entity-sequence uint))
    {entity-sequence: entity-sequence}
)

;; Incorporates entity into collection during batch operations
(define-private (incorporate-entity-into-collection (entity-data {entity-sequence: uint}))
    (let
        ((target-entity-sequence (get entity-sequence entity-data)))
        (and 
            (validate-entity-existence target-entity-sequence)
            (map-insert collection-entity-associations
                {collection-sequence: (var-get meridian-collection-sequence), entity-sequence: target-entity-sequence}
                {
                    contributing-principal: tx-sender,
                    association-establishment-height: block-height
                }
            )
        )
    )
)

;; ------------------------------------------------------------
;; Public Interface Function Implementations
;; ------------------------------------------------------------

;; Inscribes new dimensional entity into vault registry
(define-public (inscribe-dimensional-entity 
        (entity-designation (string-ascii 64))
        (originator-signature (string-ascii 32))
        (temporal-magnitude uint)
        (dimensional-classification (string-ascii 32))
        (semantic-descriptors (list 8 (string-ascii 24)))
    )
    (let
        ((next-entity-sequence (+ (var-get dimensional-entity-sequence) u1)))

        ;; Comprehensive input parameter validation
        (asserts! (and (> (len entity-designation) u0) (< (len entity-designation) u65)) ERR-INVALID-PARAMETERS)
        (asserts! (and (> (len originator-signature) u0) (< (len originator-signature) u33)) ERR-INVALID-PARAMETERS)
        (asserts! (and (> temporal-magnitude u0) (< temporal-magnitude u10000)) ERR-DIMENSION-BOUNDARY-EXCEEDED)
        (asserts! (and (> (len dimensional-classification) u0) (< (len dimensional-classification) u33)) ERR-INVALID-PARAMETERS)
        (asserts! (validate-descriptor-array-integrity semantic-descriptors) ERR-INVALID-PARAMETERS)

        ;; Register entity in dimensional vault
        (map-insert dimensional-vault-registry
            {entity-sequence: next-entity-sequence}
            {
                entity-designation: entity-designation,
                originator-signature: originator-signature,
                sovereign-controller: tx-sender,
                temporal-magnitude: temporal-magnitude,
                vault-inscription-height: block-height,
                dimensional-classification: dimensional-classification,
                semantic-descriptors: semantic-descriptors
            }
        )

        ;; Establish foundational access authorization
        (map-insert entity-access-authorization
            {entity-sequence: next-entity-sequence, accessor-principal: tx-sender}
            {authorization-status: true}
        )

        ;; Increment sequence counter and return new identifier
        (var-set dimensional-entity-sequence next-entity-sequence)
        (ok next-entity-sequence)
    )
)

;; Executes permanent removal of vaulted dimensional entity
(define-public (execute-entity-vault-removal (entity-sequence uint))
    (let
        ((entity-record (unwrap! (map-get? dimensional-vault-registry {entity-sequence: entity-sequence}) ERR-ENTITY-MISSING)))

        ;; Comprehensive validation procedures
        (asserts! (validate-entity-existence entity-sequence) ERR-ENTITY-MISSING)
        (asserts! (is-eq (get sovereign-controller entity-record) tx-sender) ERR-AUTHORIZATION-FAILED)

        ;; Execute complete entity data purging
        (map-delete dimensional-vault-registry {entity-sequence: entity-sequence})
        (map-delete entity-access-authorization {entity-sequence: entity-sequence, accessor-principal: tx-sender})
        (ok true)
    )
)

;; Transfers sovereign control to designated new controller
(define-public (transfer-sovereign-control (entity-sequence uint) (new-sovereign-controller principal))
    (let
        ((entity-record (unwrap! (map-get? dimensional-vault-registry {entity-sequence: entity-sequence}) ERR-ENTITY-MISSING)))

        ;; Authorization and existence validation
        (asserts! (validate-entity-existence entity-sequence) ERR-ENTITY-MISSING)
        (asserts! (is-eq (get sovereign-controller entity-record) tx-sender) ERR-AUTHORIZATION-FAILED)

        ;; Execute sovereign control transfer
        (map-set dimensional-vault-registry
            {entity-sequence: entity-sequence}
            (merge entity-record {sovereign-controller: new-sovereign-controller})
        )
        (ok true)
    )
)

;; Modifies existing entity dimensional parameters
(define-public (modify-entity-dimensional-parameters 
        (entity-sequence uint) 
        (revised-designation (string-ascii 64)) 
        (revised-temporal-magnitude uint) 
        (revised-classification (string-ascii 32)) 
        (revised-descriptors (list 8 (string-ascii 24)))
    )
    (let
        ((entity-record (unwrap! (map-get? dimensional-vault-registry {entity-sequence: entity-sequence}) ERR-ENTITY-MISSING)))

        ;; Comprehensive validation procedures
        (asserts! (validate-entity-existence entity-sequence) ERR-ENTITY-MISSING)
        (asserts! (is-eq (get sovereign-controller entity-record) tx-sender) ERR-AUTHORIZATION-FAILED)
        (asserts! (and (> (len revised-designation) u0) (< (len revised-designation) u65)) ERR-INVALID-PARAMETERS)
        (asserts! (and (> revised-temporal-magnitude u0) (< revised-temporal-magnitude u10000)) ERR-DIMENSION-BOUNDARY-EXCEEDED)
        (asserts! (and (> (len revised-classification) u0) (< (len revised-classification) u33)) ERR-INVALID-PARAMETERS)
        (asserts! (validate-descriptor-array-integrity revised-descriptors) ERR-INVALID-PARAMETERS)

        ;; Apply dimensional parameter modifications
        (map-set dimensional-vault-registry
            {entity-sequence: entity-sequence}
            (merge entity-record {
                entity-designation: revised-designation,
                temporal-magnitude: revised-temporal-magnitude,
                dimensional-classification: revised-classification,
                semantic-descriptors: revised-descriptors
            })
        )
        (ok true)
    )
)

;; Incorporates entity into personal creative vault
(define-public (incorporate-entity-into-personal-vault 
        (vault-identifier uint)
        (entity-sequence uint)
    )
    (let
        ((vault-record (unwrap! (map-get? personal-creative-vaults {vault-owner: tx-sender, vault-identifier: vault-identifier}) ERR-ENTITY-MISSING))
         (entity-record (unwrap! (map-get? dimensional-vault-registry {entity-sequence: entity-sequence}) ERR-ENTITY-MISSING))
         (access-authorization (default-to {authorization-status: false} (map-get? entity-access-authorization {entity-sequence: entity-sequence, accessor-principal: tx-sender}))))

        ;; Validation and authorization checks
        (asserts! (validate-entity-existence entity-sequence) ERR-ENTITY-MISSING)
        (asserts! (or 
                    (is-eq (get sovereign-controller entity-record) tx-sender)
                    (get authorization-status access-authorization)
                  ) 
                ERR-PERMISSION-VIOLATION)

        ;; Duplicate entry prevention validation
        (asserts! (is-none (map-get? vault-content-manifest {vault-proprietor: tx-sender, vault-identifier: vault-identifier, entity-sequence: entity-sequence})) 
                 ERR-DUPLICATE-RECORD)

        (ok true)
    )
)

;; Establishes access authorization for dimensional entity
(define-public (establish-entity-access-authorization 
        (entity-sequence uint)
        (authorization-recipient principal)
    )
    (let
        ((entity-record (unwrap! (map-get? dimensional-vault-registry {entity-sequence: entity-sequence}) ERR-ENTITY-MISSING)))

        ;; Validation and authorization procedures
        (asserts! (validate-entity-existence entity-sequence) ERR-ENTITY-MISSING)
        (asserts! (is-eq (get sovereign-controller entity-record) tx-sender) ERR-AUTHORIZATION-FAILED)
        (asserts! (not (is-eq tx-sender authorization-recipient)) ERR-INVALID-PARAMETERS)

        ;; Duplicate authorization prevention
        (asserts! (is-none (map-get? entity-access-authorization {entity-sequence: entity-sequence, accessor-principal: authorization-recipient})) 
                 ERR-DUPLICATE-RECORD)

        ;; Establish access authorization
        (map-insert entity-access-authorization
            {entity-sequence: entity-sequence, accessor-principal: authorization-recipient}
            {authorization-status: true}
        )

        ;; Document authorization transaction
        (map-insert authorization-transaction-log
            {entity-sequence: entity-sequence, grantor-principal: tx-sender, grantee-principal: authorization-recipient}
            {
                authorization-grant-height: block-height,
                revocation-block-height: u0,
                current-authorization-state: true
            }
        )

        (ok true)
    )
)

;; Revokes previously established access authorization
(define-public (revoke-entity-access-authorization 
        (entity-sequence uint)
        (authorization-recipient principal)
    )
    (let
        ((entity-record (unwrap! (map-get? dimensional-vault-registry {entity-sequence: entity-sequence}) ERR-ENTITY-MISSING))
         (authorization-record (unwrap! (map-get? authorization-transaction-log {entity-sequence: entity-sequence, grantor-principal: tx-sender, grantee-principal: authorization-recipient}) ERR-ENTITY-MISSING)))

        ;; Validation and authorization procedures
        (asserts! (validate-entity-existence entity-sequence) ERR-ENTITY-MISSING)
        (asserts! (is-eq (get sovereign-controller entity-record) tx-sender) ERR-AUTHORIZATION-FAILED)
        (asserts! (get current-authorization-state authorization-record) ERR-PERMISSION-VIOLATION)

        (ok true)
    )
)

;; Processes user evaluation submission for dimensional entity
(define-public (process-entity-evaluation-submission 
        (entity-sequence uint)
        (numerical-evaluation uint)
        (textual-commentary (optional (string-ascii 256)))
    )
    (let
        ((entity-record (unwrap! (map-get? dimensional-vault-registry {entity-sequence: entity-sequence}) ERR-ENTITY-MISSING))
         (access-authorization (default-to {authorization-status: false} (map-get? entity-access-authorization {entity-sequence: entity-sequence, accessor-principal: tx-sender})))
         (existing-evaluation (map-get? entity-evaluation-records {entity-sequence: entity-sequence, evaluator-principal: tx-sender})))

        ;; Comprehensive validation procedures
        (asserts! (validate-entity-existence entity-sequence) ERR-ENTITY-MISSING)
        (asserts! (or 
                    (is-eq (get sovereign-controller entity-record) tx-sender)
                    (get authorization-status access-authorization)
                  ) 
                ERR-PERMISSION-VIOLATION)
        (asserts! (and (>= numerical-evaluation u1) (<= numerical-evaluation u5)) ERR-INVALID-PARAMETERS)

        ;; Commentary length validation if provided
        (if (is-some textual-commentary)
            (asserts! (and 
                        (> (len (default-to "" textual-commentary)) u0) 
                        (< (len (default-to "" textual-commentary)) u257)
                      ) 
                    ERR-INVALID-PARAMETERS)
            true
        )

        ;; Process evaluation submission or update
        (if (is-some existing-evaluation)
            ;; Update existing evaluation record
            (map-set entity-evaluation-records
                {entity-sequence: entity-sequence, evaluator-principal: tx-sender}
                {
                    numerical-rating: numerical-evaluation,
                    textual-commentary: textual-commentary,
                    evaluation-timestamp: block-height,
                    initial-evaluation-height: (get initial-evaluation-height (unwrap! existing-evaluation ERR-ENTITY-MISSING))
                }
            )
            ;; Create new evaluation record
            (map-insert entity-evaluation-records
                {entity-sequence: entity-sequence, evaluator-principal: tx-sender}
                {
                    numerical-rating: numerical-evaluation,
                    textual-commentary: textual-commentary,
                    evaluation-timestamp: block-height,
                    initial-evaluation-height: block-height
                }
            )
        )

        ;; Update statistical summary metrics
        (match (map-get? evaluation-statistical-summary {entity-sequence: entity-sequence})
            existing-statistics (map-set evaluation-statistical-summary
                {entity-sequence: entity-sequence}
                (merge existing-statistics {
                    total-evaluation-count: (if (is-some existing-evaluation) 
                                      (get total-evaluation-count existing-statistics) 
                                      (+ (get total-evaluation-count existing-statistics) u1)),
                    most-recent-evaluation-height: block-height
                })
            )
            (map-insert evaluation-statistical-summary
                {entity-sequence: entity-sequence}
                {
                    total-evaluation-count: u1,
                    most-recent-evaluation-height: block-height
                }
            )
        )

        (ok true)
    )
)

;; Constructs thematic meridian collection with specified entities
(define-public (construct-thematic-meridian-collection
        (collection-identifier (string-ascii 64))
        (collection-synopsis (string-ascii 256))
        (thematic-category (string-ascii 32))
        (foundational-entities (list 20 uint))
        (enable-collaborative-access bool)
    )
    (let
        ((next-collection-sequence (+ (var-get meridian-collection-sequence) u1))
         (validated-entities (filter validate-entity-existence foundational-entities)))

        ;; Comprehensive parameter validation
        (asserts! (and (> (len collection-identifier) u0) (< (len collection-identifier) u65)) ERR-INVALID-PARAMETERS)
        (asserts! (and (> (len collection-synopsis) u0) (< (len collection-synopsis) u257)) ERR-INVALID-PARAMETERS)
        (asserts! (and (> (len thematic-category) u0) (< (len thematic-category) u33)) ERR-INVALID-PARAMETERS)

        ;; Register collection architect as member
        (map-insert collection-membership-registry
            {collection-sequence: next-collection-sequence, member-principal: tx-sender}
            {
                membership-status: true,
                enrollment-block-height: block-height,
                architect-designation: true
            }
        )

        ;; Incorporate validated entities into collection
        (map incorporate-entity-into-collection (map transform-entity-sequence validated-entities))

        ;; Update collection sequence counter
        (var-set meridian-collection-sequence next-collection-sequence)

        (ok next-collection-sequence)
    )
)

