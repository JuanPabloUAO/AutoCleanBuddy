use crate::models::{CleanConfig, CleanMode, CleanResult, FileRiskLevel, ScannedItem};
use chrono::Utc;
use serde::{Deserialize, Serialize};
use std::fs;
use std::path::{Path, PathBuf};

#[derive(Debug, Serialize, Deserialize)]
pub struct QuarantineManifestEntry {
    pub original_path: PathBuf,
    pub quarantined_path: PathBuf,
    pub timestamp: String,
    pub size_bytes: u64,
}

pub struct CleanExecutor;

impl CleanExecutor {
    pub fn execute(items: &[ScannedItem], config: &CleanConfig) -> CleanResult {
        let mut result = CleanResult {
            mode_executed: format!("{:?}", config.mode),
            ..Default::default()
        };

        let selected_items: Vec<&ScannedItem> = items
            .iter()
            .filter(|i| i.is_selected && i.risk_level != FileRiskLevel::ProtectedCritical)
            .collect();

        match config.mode {
            CleanMode::DryRun => {
                for item in selected_items {
                    result.items_processed += 1;
                    result.bytes_reclaimed += item.size_bytes;
                }
            }

            CleanMode::SoftDeleteTrash => {
                for item in selected_items {
                    #[cfg(feature = "native-trash")]
                    {
                        match trash::delete(&item.path) {
                            Ok(_) => {
                                result.items_processed += 1;
                                result.bytes_reclaimed += item.size_bytes;
                            }
                            Err(e) => {
                                result.items_failed += 1;
                                result.failure_reasons.push((
                                    item.path.clone(),
                                    format!("Native trash operation failed: {}", e),
                                ));
                            }
                        }
                    }

                    #[cfg(not(feature = "native-trash"))]
                    {
                        if let Err(e) = Self::stage_file(&item.path, config.quarantine_dir.as_deref()) {
                            result.items_failed += 1;
                            result.failure_reasons.push((item.path.clone(), e));
                        } else {
                            result.items_processed += 1;
                            result.bytes_reclaimed += item.size_bytes;
                        }
                    }
                }
            }

            CleanMode::QuarantineStaging => {
                for item in selected_items {
                    if let Err(e) = Self::stage_file(&item.path, config.quarantine_dir.as_deref()) {
                        result.items_failed += 1;
                        result.failure_reasons.push((item.path.clone(), e));
                    } else {
                        result.items_processed += 1;
                        result.bytes_reclaimed += item.size_bytes;
                    }
                }
            }

            CleanMode::PermanentDelete => {
                for item in selected_items {
                    if item.risk_level != FileRiskLevel::SafeToPurge {
                        result.items_failed += 1;
                        result.failure_reasons.push((
                            item.path.clone(),
                            "Permanent delete rejected: item risk level is not SafeToPurge".to_string(),
                        ));
                        continue;
                    }

                    let res = if item.path.is_dir() {
                        fs::remove_dir(&item.path)
                    } else {
                        fs::remove_file(&item.path)
                    };

                    match res {
                        Ok(_) => {
                            result.items_processed += 1;
                            result.bytes_reclaimed += item.size_bytes;
                        }
                        Err(e) => {
                            result.items_failed += 1;
                            result.failure_reasons.push((
                                item.path.clone(),
                                format!("OS filesystem unlink failed: {}", e),
                            ));
                        }
                    }
                }
            }
        }

        result
    }

    fn stage_file(file_path: &Path, custom_quarantine: Option<&Path>) -> Result<(), String> {
        let base_dir = if let Some(dir) = custom_quarantine {
            dir.to_path_buf()
        } else {
            std::env::temp_dir().join(".autoclean_buddy_quarantine")
        };

        fs::create_dir_all(&base_dir).map_err(|e| e.to_string())?;

        let file_name = file_path
            .file_name()
            .and_then(|n| n.to_str())
            .unwrap_or("item");
        let unique_name = format!("{}_{}", Utc::now().timestamp_millis(), file_name);
        let dest = base_dir.join(unique_name);

        fs::rename(file_path, &dest).map_err(|e| format!("Move to quarantine failed: {}", e))?;

        let manifest_path = base_dir.join("manifest.jsonl");
        let entry = QuarantineManifestEntry {
            original_path: file_path.to_path_buf(),
            quarantined_path: dest,
            timestamp: Utc::now().to_rfc3339(),
            size_bytes: fs::metadata(file_path).map(|m| m.len()).unwrap_or(0),
        };

        if let Ok(json_line) = serde_json::to_string(&entry) {
            use std::io::Write;
            if let Ok(mut f) = fs::OpenOptions::new()
                .create(true)
                .append(true)
                .open(manifest_path)
            {
                let _ = writeln!(f, "{}", json_line);
            }
        }

        Ok(())
    }
}
