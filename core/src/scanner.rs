use crate::heuristics::{DuplicateDetector, HeuristicEngine};
use crate::models::{FileRiskLevel, JunkCategory, ScanSummary, ScannedItem};
use crate::safety::SafetyEngine;
use chrono::{DateTime, Utc};
use std::path::{Path, PathBuf};
use std::time::Instant;
use walkdir::WalkDir;

pub struct Scanner {
    safety_engine: SafetyEngine,
    check_duplicates: bool,
}

impl Scanner {
    pub fn new(min_age_days: u32, check_duplicates: bool) -> Self {
        Self {
            safety_engine: SafetyEngine::new(min_age_days),
            check_duplicates,
        }
    }

    pub fn scan_directories(&self, target_roots: &[PathBuf]) -> ScanSummary {
        let start_time = Instant::now();
        let mut total_files_checked = 0;
        let mut candidate_items = Vec::new();
        let mut total_reclaimable_bytes = 0;
        let mut dup_detector = DuplicateDetector::new();

        for root in target_roots {
            if !root.exists() {
                continue;
            }

            for entry in WalkDir::new(root)
                .follow_links(false)
                .into_iter()
                .filter_map(|e| e.ok())
            {
                total_files_checked += 1;
                let path = entry.path();

                if entry.file_type().is_dir() {
                    if let Ok(mut read_dir) = std::fs::read_dir(path) {
                        if read_dir.next().is_none() && path != root {
                            let (risk_level, reason) = self.safety_engine.evaluate_risk(
                                path,
                                JunkCategory::EmptyFolders,
                                None,
                                None,
                            );

                            if risk_level != FileRiskLevel::ProtectedCritical {
                                candidate_items.push(ScannedItem {
                                    path: path.to_path_buf(),
                                    size_bytes: 0,
                                    category: JunkCategory::EmptyFolders,
                                    risk_level,
                                    last_modified: None,
                                    last_accessed: None,
                                    reason,
                                    is_selected: risk_level == FileRiskLevel::SafeToPurge,
                                });
                            }
                        }
                    }
                    continue;
                }

                if !entry.file_type().is_file() {
                    continue;
                }

                let metadata = match entry.metadata() {
                    Ok(m) => m,
                    Err(_) => continue,
                };

                let file_size = metadata.len();
                let mtime: Option<DateTime<Utc>> = metadata
                    .modified()
                    .ok()
                    .map(|st| DateTime::<Utc>::from(st));
                let atime: Option<DateTime<Utc>> = metadata
                    .accessed()
                    .ok()
                    .map(|st| DateTime::<Utc>::from(st));

                if self.check_duplicates {
                    dup_detector.register_file(path.to_path_buf(), file_size);
                }

                if let Some(category) = HeuristicEngine::classify_path(path) {
                    let (risk_level, reason) =
                        self.safety_engine.evaluate_risk(path, category, mtime, atime);

                    if risk_level != FileRiskLevel::ProtectedCritical {
                        total_reclaimable_bytes += file_size;
                        candidate_items.push(ScannedItem {
                            path: path.to_path_buf(),
                            size_bytes: file_size,
                            category,
                            risk_level,
                            last_modified: mtime,
                            last_accessed: atime,
                            reason,
                            is_selected: risk_level == FileRiskLevel::SafeToPurge,
                        });
                    }
                }
            }
        }

        if self.check_duplicates {
            for (_original, duplicate_path) in dup_detector.find_duplicates() {
                if let Ok(meta) = std::fs::metadata(&duplicate_path) {
                    let size = meta.len();
                    let (risk_level, reason) = self.safety_engine.evaluate_risk(
                        &duplicate_path,
                        JunkCategory::DuplicateMedia,
                        None,
                        None,
                    );

                    if risk_level != FileRiskLevel::ProtectedCritical {
                        total_reclaimable_bytes += size;
                        candidate_items.push(ScannedItem {
                            path: duplicate_path,
                            size_bytes: size,
                            category: JunkCategory::DuplicateMedia,
                            risk_level,
                            last_modified: None,
                            last_accessed: None,
                            reason,
                            is_selected: false,
                        });
                    }
                }
            }
        }

        ScanSummary {
            total_files_checked,
            candidate_items,
            total_reclaimable_bytes,
            scan_duration_ms: start_time.elapsed().as_millis() as u64,
            target_paths: target_roots.to_vec(),
        }
    }
}
