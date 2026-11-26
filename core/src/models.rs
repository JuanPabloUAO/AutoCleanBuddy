use chrono::{DateTime, Utc};
use serde::{Deserialize, Serialize};
use std::path::PathBuf;

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, Serialize, Deserialize)]
pub enum JunkCategory {
    SystemCache,
    AppCache,
    TempFiles,
    LogFiles,
    CrashDumps,
    EmptyFolders,
    DuplicateMedia,
    BrokenSymlinks,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Serialize, Deserialize)]
pub enum FileRiskLevel {
    SafeToPurge = 0,
    ReviewRecommended = 1,
    ProtectedCritical = 2,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct ScannedItem {
    pub path: PathBuf,
    pub size_bytes: u64,
    pub category: JunkCategory,
    pub risk_level: FileRiskLevel,
    pub last_modified: Option<DateTime<Utc>>,
    pub last_accessed: Option<DateTime<Utc>>,
    pub reason: String,
    pub is_selected: bool,
}

#[derive(Debug, Clone, Serialize, Deserialize, Default)]
pub struct ScanSummary {
    pub total_files_checked: usize,
    pub candidate_items: Vec<ScannedItem>,
    pub total_reclaimable_bytes: u64,
    pub scan_duration_ms: u64,
    pub target_paths: Vec<PathBuf>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize)]
pub enum CleanMode {
    DryRun,
    SoftDeleteTrash,
    QuarantineStaging,
    PermanentDelete,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct CleanConfig {
    pub mode: CleanMode,
    pub min_age_days: u32,
    pub quarantine_dir: Option<PathBuf>,
    pub bypass_trash_if_failed: bool,
}

impl Default for CleanConfig {
    fn default() -> Self {
        Self {
            mode: CleanMode::SoftDeleteTrash,
            min_age_days: 7,
            quarantine_dir: None,
            bypass_trash_if_failed: false,
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, Default)]
pub struct CleanResult {
    pub items_processed: usize,
    pub bytes_reclaimed: u64,
    pub items_failed: usize,
    pub failure_reasons: Vec<(PathBuf, String)>,
    pub mode_executed: String,
}
