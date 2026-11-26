use crate::models::{FileRiskLevel, JunkCategory};
use chrono::{DateTime, Duration, Utc};
use std::path::Path;

pub struct SafetyEngine {
    pub min_age_days: u32,
    never_touch_prefixes: Vec<String>,
    never_touch_exact_names: Vec<String>,
    sensitive_extensions: Vec<String>,
}

impl Default for SafetyEngine {
    fn default() -> Self {
        Self::new(7)
    }
}

impl SafetyEngine {
    pub fn new(min_age_days: u32) -> Self {
        let never_touch_prefixes = vec![
            "c:\\windows".to_string(),
            "c:\\program files".to_string(),
            "c:\\program files (x86)".to_string(),
            "c:\\recovery".to_string(),
            "c:\\boot".to_string(),
            "/system".to_string(),
            "/usr".to_string(),
            "/bin".to_string(),
            "/sbin".to_string(),
            "/etc".to_string(),
            "/library/preferences".to_string(),
            "/library/keychains".to_string(),
            "/proc".to_string(),
            "/sys".to_string(),
            "/dev".to_string(),
            "/data/data".to_string(),
        ];

        let never_touch_exact_names = vec![
            "ntuser.dat".to_string(),
            "bootstat.dat".to_string(),
            "pagefile.sys".to_string(),
            "hiberfil.sys".to_string(),
            "swapfile.sys".to_string(),
            ".git".to_string(),
            ".gitignore".to_string(),
            ".ssh".to_string(),
            "id_rsa".to_string(),
            "id_ed25519".to_string(),
            "authorized_keys".to_string(),
            "known_hosts".to_string(),
        ];

        let sensitive_extensions = vec![
            "exe".to_string(),
            "dll".to_string(),
            "sys".to_string(),
            "dylib".to_string(),
            "so".to_string(),
            "key".to_string(),
            "pem".to_string(),
            "p12".to_string(),
            "kdbx".to_string(),
            "wallet".to_string(),
            "env".to_string(),
            "config".to_string(),
        ];

        Self {
            min_age_days,
            never_touch_prefixes,
            never_touch_exact_names,
            sensitive_extensions,
        }
    }

    pub fn evaluate_risk(
        &self,
        path: &Path,
        category: JunkCategory,
        mtime: Option<DateTime<Utc>>,
        atime: Option<DateTime<Utc>>,
    ) -> (FileRiskLevel, String) {
        let path_str = path.to_string_lossy().to_lowercase();

        for prefix in &self.never_touch_prefixes {
            if path_str.starts_with(prefix) {
                return (
                    FileRiskLevel::ProtectedCritical,
                    format!("Path is located within critical OS hierarchy: {}", prefix),
                );
            }
        }

        if let Some(file_name) = path.file_name().and_then(|n| n.to_str()) {
            let lower_name = file_name.to_lowercase();
            for exact in &self.never_touch_exact_names {
                if lower_name == *exact || lower_name.starts_with("ntuser.dat") {
                    return (
                        FileRiskLevel::ProtectedCritical,
                        format!("Critical system/security file name match: {}", exact),
                    );
                }
            }

            if let Some(ext) = path.extension().and_then(|e| e.to_str()) {
                let lower_ext = ext.to_lowercase();
                if self.sensitive_extensions.contains(&lower_ext) {
                    return (
                        FileRiskLevel::ProtectedCritical,
                        format!("File possesses protected/executable extension: .{}", lower_ext),
                    );
                }
            }
        }

        if path_str.contains("/.git/") || path_str.contains("\\.git\\") {
            return (
                FileRiskLevel::ProtectedCritical,
                "File belongs to a version-controlled repository (.git)".to_string(),
            );
        }

        let now = Utc::now();
        let min_age = Duration::days(self.min_age_days as i64);

        let is_recent = match (mtime, atime) {
            (Some(m), Some(a)) => (now - m < min_age) && (now - a < min_age),
            (Some(m), None) => now - m < min_age,
            (None, Some(a)) => now - a < min_age,
            (None, None) => false,
        };

        if is_recent {
            return (
                FileRiskLevel::ReviewRecommended,
                format!(
                    "File was modified/accessed recently (< {} days). Review recommended.",
                    self.min_age_days
                ),
            );
        }

        match category {
            JunkCategory::TempFiles | JunkCategory::SystemCache | JunkCategory::AppCache => {
                (FileRiskLevel::SafeToPurge, "Verified aged cache/temp artifact.".to_string())
            }
            JunkCategory::LogFiles | JunkCategory::CrashDumps => {
                (FileRiskLevel::SafeToPurge, "Aged diagnostic log or crash dump.".to_string())
            }
            JunkCategory::EmptyFolders => {
                (FileRiskLevel::SafeToPurge, "Empty directory tree node.".to_string())
            }
            JunkCategory::DuplicateMedia => (
                FileRiskLevel::ReviewRecommended,
                "Duplicate media detected. User inspection recommended before purge.".to_string(),
            ),
            JunkCategory::BrokenSymlinks => (
                FileRiskLevel::ReviewRecommended,
                "Dangling symbolic link targeting non-existent inode.".to_string(),
            ),
        }
    }
}
