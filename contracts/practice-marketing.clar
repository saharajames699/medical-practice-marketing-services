(define-constant ERR-UNAUTHORIZED (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-INVALID-VALUE (err u102))

(define-data-var marketing-manager principal tx-sender)

(define-map medical-practices
  { practice-id: uint }
  {
    name: (string-ascii 100),
    location: (string-ascii 100),
    specialty: (string-ascii 50),
    website-url: (string-ascii 100),
    registration-date: uint
  }
)

(define-map marketing-campaigns
  { practice-id: uint, campaign-id: uint }
  {
    campaign-name: (string-ascii 100),
    channel: (string-ascii 50),
    budget: uint,
    impressions: uint,
    conversions: uint
  }
)

(define-map reputation-metrics
  { practice-id: uint, metric-id: uint }
  {
    review-platform: (string-ascii 50),
    rating: uint,
    review-count: uint,
    sentiment-score: uint
  }
)

(define-map patient-acquisition-tracking
  { practice-id: uint, acquisition-id: uint }
  {
    acquisition-source: (string-ascii 50),
    new-patients: uint,
    cost-per-acquisition: uint,
    month: uint
  }
)

(define-data-var next-practice-id uint u0)
(define-data-var next-campaign-id uint u0)
(define-data-var next-metric-id uint u0)
(define-data-var next-acquisition-id uint u0)

(define-public (register-practice (name (string-ascii 100)) (location (string-ascii 100)) (specialty (string-ascii 50)) (website (string-ascii 100)))
  (let ((practice-id (var-get next-practice-id)))
    (begin
      (map-insert medical-practices
        { practice-id: practice-id }
        {
          name: name,
          location: location,
          specialty: specialty,
          website-url: website,
          registration-date: u1
        }
      )
      (var-set next-practice-id (+ practice-id u1))
      (ok practice-id)
    )
  )
)

(define-public (create-marketing-campaign (practice-id uint) (campaign-name (string-ascii 100)) (channel (string-ascii 50)) (budget uint))
  (let ((campaign-id (var-get next-campaign-id)))
    (begin
      (map-insert marketing-campaigns
        { practice-id: practice-id, campaign-id: campaign-id }
        {
          campaign-name: campaign-name,
          channel: channel,
          budget: budget,
          impressions: u0,
          conversions: u0
        }
      )
      (var-set next-campaign-id (+ campaign-id u1))
      (ok campaign-id)
    )
  )
)

(define-public (update-campaign-performance (practice-id uint) (campaign-id uint) (impressions uint) (conversions uint))
  (let ((campaign (map-get? marketing-campaigns { practice-id: practice-id, campaign-id: campaign-id })))
    (match campaign
      camp-data
        (ok (map-set marketing-campaigns
          { practice-id: practice-id, campaign-id: campaign-id }
          (merge camp-data { impressions: impressions, conversions: conversions })
        ))
      (err ERR-NOT-FOUND)
    )
  )
)

(define-public (record-reputation-metric (practice-id uint) (platform (string-ascii 50)) (rating uint) (review-count uint) (sentiment uint))
  (let ((metric-id (var-get next-metric-id)))
    (begin
      (map-insert reputation-metrics
        { practice-id: practice-id, metric-id: metric-id }
        {
          review-platform: platform,
          rating: rating,
          review-count: review-count,
          sentiment-score: sentiment
        }
      )
      (var-set next-metric-id (+ metric-id u1))
      (ok metric-id)
    )
  )
)

(define-public (track-patient-acquisition (practice-id uint) (source (string-ascii 50)) (new-patients uint) (cpa uint) (month uint))
  (let ((acquisition-id (var-get next-acquisition-id)))
    (begin
      (map-insert patient-acquisition-tracking
        { practice-id: practice-id, acquisition-id: acquisition-id }
        {
          acquisition-source: source,
          new-patients: new-patients,
          cost-per-acquisition: cpa,
          month: month
        }
      )
      (var-set next-acquisition-id (+ acquisition-id u1))
      (ok acquisition-id)
    )
  )
)

(define-read-only (get-practice (practice-id uint))
  (map-get? medical-practices { practice-id: practice-id })
)

(define-read-only (get-campaign (practice-id uint) (campaign-id uint))
  (map-get? marketing-campaigns { practice-id: practice-id, campaign-id: campaign-id })
)

(define-read-only (get-reputation (practice-id uint) (metric-id uint))
  (map-get? reputation-metrics { practice-id: practice-id, metric-id: metric-id })
)

(define-read-only (get-acquisition-data (practice-id uint) (acquisition-id uint))
  (map-get? patient-acquisition-tracking { practice-id: practice-id, acquisition-id: acquisition-id })
)