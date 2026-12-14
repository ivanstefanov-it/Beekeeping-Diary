import SwiftUI
import StoreKit

@Observable
final class ReviewManager {
    static let shared = ReviewManager()
    
    // Target thresholds for triggering review requests
    private let targetCounts: Set<Int> = [10, 35, 75]
    
    // For testing purposes
//    private let targetCounts: Set<Int> = [2, 5, 75]
    
    // Persisted state in UserDefaults
    private var actionCount: Int {
        get { UserDefaults.standard.integer(forKey: "review_action_count") }
        set { UserDefaults.standard.set(newValue, forKey: "review_action_count") }
    }
    
    private var firstActionDate: Date? {
        get { UserDefaults.standard.object(forKey: "review_first_action_date") as? Date }
        set { UserDefaults.standard.set(newValue, forKey: "review_first_action_date") }
    }
    
    private init() {}
    
    /// Call this whenever the target user interaction occurs.
    @MainActor
    func registerAction(requestReview: RequestReviewAction) {
        let now = Date()
        
        // Initialize or check 1-year reset period
        if let startDate = firstActionDate {
            let oneYearInSeconds: TimeInterval = 365 * 24 * 60 * 60
            if now.timeIntervalSince(startDate) >= oneYearInSeconds {
                // More than a year has passed — reset the counter and update the reference date
                actionCount = 0
                firstActionDate = now
            }
        } else {
            // First time tracking an action
            firstActionDate = now
        }
        
        // Increment action count
        actionCount += 1
        
        // Check if current count matches target thresholds
        if targetCounts.contains(actionCount) {
            requestReview()
        }
    }
}
