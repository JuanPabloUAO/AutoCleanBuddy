pub mod ffi;
pub mod heuristics;
pub mod models;
pub mod quarantine;
pub mod safety;
pub mod scanner;

pub use heuristics::HeuristicEngine;
pub use models::*;
pub use quarantine::CleanExecutor;
pub use safety::SafetyEngine;
pub use scanner::Scanner;

#[cfg(test)]
mod tests {
    use super::*;
    use chrono::{Duration, Utc};
    use std::path::PathBuf;

    #[test]
    fn test_system_allowlist_protection() {
        let safety = SafetyEngine::new(7);
        let win_path = PathBuf::from("C:\\Windows\\System32\\test.tmp");
        let (risk, reason) = safety.evaluate_risk(&win_path, JunkCategory::TempFiles, None, None);
        assert_eq!(risk, FileRiskLevel::ProtectedCritical);
        assert!(reason.contains("critical OS hierarchy"));

        let mac_path = PathBuf::from("/System/Library/Caches/cache.db");
        let (mac_risk, _) = safety.evaluate_risk(&mac_path, JunkCategory::SystemCache, None, None);
        assert_eq!(mac_risk, FileRiskLevel::ProtectedCritical);
    }

    #[test]
    fn test_sensitive_extensions_protection() {
        let safety = SafetyEngine::new(7);
        let key_file = PathBuf::from("/home/user/temp/private.key");
        let (risk, reason) = safety.evaluate_risk(&key_file, JunkCategory::TempFiles, None, None);
        assert_eq!(risk, FileRiskLevel::ProtectedCritical);
        assert!(reason.contains("protected/executable extension"));
    }

    #[test]
    fn test_time_decay_recent_file_warning() {
        let safety = SafetyEngine::new(7);
        let recent_temp = PathBuf::from("C:\\Users\\User\\AppData\\Local\\Temp\\active_session.tmp");
        let mtime = Some(Utc::now() - Duration::hours(2));
        let (risk, reason) = safety.evaluate_risk(&recent_temp, JunkCategory::TempFiles, mtime, None);
        assert_eq!(risk, FileRiskLevel::ReviewRecommended);
        assert!(reason.contains("recently"));
    }

    #[test]
    fn test_aged_temp_file_safe_to_purge() {
        let safety = SafetyEngine::new(7);
        let old_temp = PathBuf::from("C:\\Users\\User\\AppData\\Local\\Temp\\orphan_123.tmp");
        let mtime = Some(Utc::now() - Duration::days(15));
        let (risk, _) = safety.evaluate_risk(&old_temp, JunkCategory::TempFiles, mtime, None);
        assert_eq!(risk, FileRiskLevel::SafeToPurge);
    }

    #[test]
    fn test_dry_run_execution() {
        let item = ScannedItem {
            path: PathBuf::from("/tmp/old_cache.tmp"),
            size_bytes: 1048576,
            category: JunkCategory::TempFiles,
            risk_level: FileRiskLevel::SafeToPurge,
            last_modified: None,
            last_accessed: None,
            reason: "Safe old temp file".to_string(),
            is_selected: true,
        };

        let config = CleanConfig {
            mode: CleanMode::DryRun,
            ..Default::default()
        };

        let result = CleanExecutor::execute(&[item], &config);
        assert_eq!(result.items_processed, 1);
        assert_eq!(result.bytes_reclaimed, 1048576);
        assert_eq!(result.items_failed, 0);
    }
}
