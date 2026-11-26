use crate::models::{CleanConfig, ScanSummary, ScannedItem};
use crate::quarantine::CleanExecutor;
use crate::scanner::Scanner;
use std::ffi::{CStr, CString};
use std::os::raw::c_char;
use std::path::PathBuf;

#[no_mangle]
pub extern "C" fn autoclean_scan_json(
    targets_json_ptr: *const c_char,
    min_age_days: u32,
    check_duplicates: bool,
) -> *mut c_char {
    if targets_json_ptr.is_null() {
        return std::ptr::null_mut();
    }

    let c_str = unsafe { CStr::from_ptr(targets_json_ptr) };
    let targets_str = match c_str.to_str() {
        Ok(s) => s,
        Err(_) => return std::ptr::null_mut(),
    };

    let target_paths: Vec<PathBuf> = serde_json::from_str(targets_str).unwrap_or_default();
    let scanner = Scanner::new(min_age_days, check_duplicates);
    let summary: ScanSummary = scanner.scan_directories(&target_paths);

    let serialized = serde_json::to_string(&summary).unwrap_or_else(|_| "{}".to_string());
    CString::new(serialized).map(|c| c.into_raw()).unwrap_or(std::ptr::null_mut())
}

#[no_mangle]
pub extern "C" fn autoclean_clean_json(
    items_json_ptr: *const c_char,
    config_json_ptr: *const c_char,
) -> *mut c_char {
    if items_json_ptr.is_null() || config_json_ptr.is_null() {
        return std::ptr::null_mut();
    }

    let items_c_str = unsafe { CStr::from_ptr(items_json_ptr) };
    let config_c_str = unsafe { CStr::from_ptr(config_json_ptr) };

    let items_str = match items_c_str.to_str() {
        Ok(s) => s,
        Err(_) => return std::ptr::null_mut(),
    };

    let config_str = match config_c_str.to_str() {
        Ok(s) => s,
        Err(_) => return std::ptr::null_mut(),
    };

    let items: Vec<ScannedItem> = serde_json::from_str(items_str).unwrap_or_default();
    let config: CleanConfig = serde_json::from_str(config_str).unwrap_or_default();

    let result = CleanExecutor::execute(&items, &config);
    let serialized = serde_json::to_string(&result).unwrap_or_else(|_| "{}".to_string());
    CString::new(serialized).map(|c| c.into_raw()).unwrap_or(std::ptr::null_mut())
}

#[no_mangle]
pub extern "C" fn autoclean_free_string(ptr: *mut c_char) {
    if !ptr.is_null() {
        unsafe {
            let _ = CString::from_raw(ptr);
        }
    }
}
