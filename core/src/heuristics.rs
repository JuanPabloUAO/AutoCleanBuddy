use crate::models::JunkCategory;
use sha2::{Digest, Sha256};
use std::collections::HashMap;
use std::fs::File;
use std::io::{Read, Seek, SeekFrom};
use std::path::{Path, PathBuf};

pub struct HeuristicEngine;

impl HeuristicEngine {
    pub fn classify_path(path: &Path) -> Option<JunkCategory> {
        let path_str = path.to_string_lossy().to_lowercase();
        let file_name = path.file_name().and_then(|n| n.to_str()).unwrap_or("").to_lowercase();
        let extension = path.extension().and_then(|e| e.to_str()).unwrap_or("").to_lowercase();

        if extension == "tmp" || file_name.starts_with('~') || file_name.starts_with(".~")
            || extension == "swp" || path_str.contains("/temp/") || path_str.contains("\\temp\\")
            || path_str.contains("/tmp/") || path_str.ends_with("/tmp")
        {
            return Some(JunkCategory::TempFiles);
        }

        if file_name == "thumbs.db"
            || file_name == "ehthumbs.db"
            || file_name == ".ds_store"
            || file_name.starts_with("thumbcache_")
            || path_str.contains("/caches/")
            || path_str.contains("\\cache\\")
            || path_str.contains("/cache/")
            || path_str.contains("/cacheddata/")
            || path_str.contains("\\cacheddata\\")
        {
            return Some(JunkCategory::SystemCache);
        }

        if extension == "log" || extension == "old" || extension == "bak" || file_name.ends_with(".log.1") {
            return Some(JunkCategory::LogFiles);
        }

        if extension == "dmp" || extension == "mdmp" || extension == "crash" || file_name.starts_with("core.") {
            return Some(JunkCategory::CrashDumps);
        }

        None
    }
}

pub struct DuplicateDetector {
    size_map: HashMap<u64, Vec<PathBuf>>,
}

impl DuplicateDetector {
    pub fn new() -> Self {
        Self {
            size_map: HashMap::new(),
        }
    }

    pub fn register_file(&mut self, path: PathBuf, size: u64) {
        if size > 1024 {
            self.size_map.entry(size).or_default().push(path);
        }
    }

    pub fn find_duplicates(&self) -> Vec<(PathBuf, PathBuf)> {
        let mut duplicates = Vec::new();

        for (_size, candidates) in self.size_map.iter().filter(|(_, list)| list.len() > 1) {
            let mut prefix_map: HashMap<Vec<u8>, Vec<&PathBuf>> = HashMap::new();

            for path in candidates {
                if let Ok(prefix) = Self::read_prefix(path, 4096) {
                    prefix_map.entry(prefix).or_default().push(path);
                }
            }

            for (_prefix, prefix_group) in prefix_map.iter().filter(|(_, g)| g.len() > 1) {
                let mut hash_map: HashMap<String, &PathBuf> = HashMap::new();

                for &path in prefix_group {
                    if let Ok(full_hash) = Self::compute_sha256(path) {
                        if let Some(&original) = hash_map.get(&full_hash) {
                            duplicates.push((original.clone(), path.clone()));
                        } else {
                            hash_map.insert(full_hash, path);
                        }
                    }
                }
            }
        }

        duplicates
    }

    fn read_prefix(path: &Path, len: usize) -> std::io::Result<Vec<u8>> {
        let mut file = File::open(path)?;
        let mut buffer = vec![0u8; len];
        let bytes_read = file.read(&mut buffer)?;
        buffer.truncate(bytes_read);
        Ok(buffer)
    }

    fn compute_sha256(path: &Path) -> std::io::Result<String> {
        let mut file = File::open(path)?;
        file.seek(SeekFrom::Start(0))?;
        let mut hasher = Sha256::new();
        let mut buffer = [0u8; 8192];

        loop {
            let n = file.read(&mut buffer)?;
            if n == 0 {
                break;
            }
            hasher.update(&buffer[..n]);
        }

        Ok(format!("{:x}", hasher.finalize()))
    }
}
