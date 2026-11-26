#!/usr/bin/env python3
"""
AutoClean Buddy - Reference CLI & Test Harness
Cross-platform implementation of the Heuristic Safety Engine, Buddy Persona & Monetization Simulation.
"""

import os
import sys
import time
import json
import hashlib
import argparse
from datetime import datetime, timezone, timedelta
from pathlib import Path

# --- BUDDY PERSONA & ANSI ART ---
BUDDY_BANNER = r"""
   /\_/\    [ AutoClean Buddy v1.0 • Commercial Release Candidate ]
  ( o.o )   "¡Hola! Soy Buddy, tu asistente de limpieza."
   > ^ <    Mantenimiento Inteligente & Seguro • Monetizado con AdMob
"""

class BuddyMascot:
    @staticmethod
    def speak(message: str, emotion: str = "happy"):
        faces = {
            "happy": "( ^_^ )",
            "searching": "( o_o )?",
            "cleaning": "( >_< )~*",
            "alert": "( !__! )",
            "done": "( *^_^* )",
        }
        face = faces.get(emotion, "( ^_^ )")
        print(f"\nBuddy {face} : {message}\n")


# --- SAFETY ENGINE & MODELS ---
class FileRiskLevel:
    SAFE_TO_PURGE = 0
    REVIEW_RECOMMENDED = 1
    PROTECTED_CRITICAL = 2

class JunkCategory:
    SYSTEM_CACHE = "SystemCache"
    APP_CACHE = "AppCache"
    TEMP_FILES = "TempFiles"
    LOG_FILES = "LogFiles"
    CRASH_DUMPS = "CrashDumps"
    EMPTY_FOLDERS = "EmptyFolders"
    DUPLICATE_MEDIA = "DuplicateMedia"

class SafetyEngine:
    def __init__(self, min_age_days: int = 7):
        self.min_age_days = min_age_days
        self.never_touch_prefixes = [
            "c:\\windows",
            "c:\\program files",
            "c:\\program files (x86)",
            "c:\\recovery",
            "c:\\boot",
            "/system",
            "/usr",
            "/bin",
            "/sbin",
            "/etc",
            "/proc",
            "/sys",
            "/dev",
            "/data/data",
        ]
        self.never_touch_names = {
            "ntuser.dat", "bootstat.dat", "pagefile.sys", "hiberfil.sys",
            "swapfile.sys", ".git", ".gitignore", ".ssh", "id_rsa", "id_ed25519"
        }
        self.sensitive_extensions = {
            "exe", "dll", "sys", "dylib", "so", "key", "pem", "p12", "kdbx", "wallet", "env"
        }

    def evaluate_risk(self, path: Path, category: str, mtime: float) -> tuple[int, str]:
        path_str = str(path).lower()

        for prefix in self.never_touch_prefixes:
            if path_str.startswith(prefix):
                return FileRiskLevel.PROTECTED_CRITICAL, f"Ubicado en jerarquía crítica del SO ({prefix})"

        if "/.git/" in path_str.replace("\\", "/") or path_str.endswith(".git"):
            return FileRiskLevel.PROTECTED_CRITICAL, "Pertenece a un repositorio de código (.git)"

        name_lower = path.name.lower()
        if name_lower in self.never_touch_names or name_lower.startswith("ntuser.dat"):
            return FileRiskLevel.PROTECTED_CRITICAL, f"Nombre de archivo de sistema protegido ({name_lower})"

        ext = path.suffix.lstrip(".").lower()
        if ext in self.sensitive_extensions:
            return FileRiskLevel.PROTECTED_CRITICAL, f"Extensión de archivo protegida o ejecutable (.{ext})"

        age_days = (time.time() - mtime) / 86400.0
        if age_days < self.min_age_days:
            return FileRiskLevel.REVIEW_RECOMMENDED, f"Modificado recientemente ({age_days:.1f} días < {self.min_age_days} días)"

        return FileRiskLevel.SAFE_TO_PURGE, f"Residual verificado con antigüedad de {age_days:.1f} días."


# --- HEURISTIC ENGINE ---
class HeuristicEngine:
    @staticmethod
    def classify(path: Path) -> str | None:
        name = path.name.lower()
        ext = path.suffix.lstrip(".").lower()
        p_str = str(path).lower().replace("\\", "/")

        if ext == "tmp" or name.startswith("~") or name.startswith(".~") or "/temp/" in p_str or "/tmp/" in p_str:
            return JunkCategory.TEMP_FILES

        if name in ("thumbs.db", "ehthumbs.db", ".ds_store") or name.startswith("thumbcache_") or "/cache/" in p_str:
            return JunkCategory.SYSTEM_CACHE

        if ext in ("log", "old", "bak") or name.endswith(".log.1"):
            return JunkCategory.LOG_FILES

        if ext in ("dmp", "mdmp", "crash") or name.startswith("core."):
            return JunkCategory.CRASH_DUMPS

        return None


# --- SCANNER & CLEANER ---
class AutoCleanScanner:
    def __init__(self, min_age_days: int = 7, max_items: int = 200):
        self.safety = SafetyEngine(min_age_days=min_age_days)
        self.max_items = max_items

    def scan(self, target_dirs: list[Path]) -> list[dict]:
        candidates = []
        for target in target_dirs:
            if not target.exists():
                continue

            for root, dirs, files in os.walk(target):
                dirs[:] = [d for d in dirs if not d.startswith(".") and d.lower() != "windows"]

                for f in files:
                    file_path = Path(root) / f
                    category = HeuristicEngine.classify(file_path)
                    if not category:
                        continue

                    try:
                        stat = file_path.stat()
                        risk_level, reason = self.safety.evaluate_risk(file_path, category, stat.st_mtime)

                        if risk_level != FileRiskLevel.PROTECTED_CRITICAL:
                            candidates.append({
                                "path": str(file_path),
                                "size_bytes": stat.st_size,
                                "category": category,
                                "risk_level": risk_level,
                                "reason": reason,
                                "is_selected": (risk_level == FileRiskLevel.SAFE_TO_PURGE)
                            })
                            if len(candidates) >= self.max_items:
                                return candidates
                    except (PermissionError, FileNotFoundError):
                        continue

        return candidates


def run_tests():
    print("\n--- EJECUTANDO SUITE DE PRUEBAS DEL MOTOR HEURÍSTICO ---")
    safety = SafetyEngine(min_age_days=7)

    r1, _ = safety.evaluate_risk(Path(r"C:\Windows\System32\driver.tmp"), JunkCategory.TEMP_FILES, time.time() - 999999)
    assert r1 == FileRiskLevel.PROTECTED_CRITICAL, "Falló protección C:\\Windows"
    print("[PASS] Test 1: Protección de rutas críticas del SO (C:\\Windows)")

    r2, _ = safety.evaluate_risk(Path(r"C:\Users\test\AppData\Local\Temp\secret.key"), JunkCategory.TEMP_FILES, time.time() - 999999)
    assert r2 == FileRiskLevel.PROTECTED_CRITICAL, "Falló protección de extensiones críticas (.key)"
    print("[PASS] Test 2: Protección de extensiones sensibles (.key, .pem, .exe)")

    r3, _ = safety.evaluate_risk(Path(r"C:\Users\test\AppData\Local\Temp\active.tmp"), JunkCategory.TEMP_FILES, time.time() - 3600)
    assert r3 == FileRiskLevel.REVIEW_RECOMMENDED, "Falló detección de archivo reciente"
    print("[PASS] Test 3: Criterio de decaimiento temporal (archivo reciente)")

    r4, _ = safety.evaluate_risk(Path(r"C:\Users\test\AppData\Local\Temp\orphan.tmp"), JunkCategory.TEMP_FILES, time.time() - (15 * 86400))
    assert r4 == FileRiskLevel.SAFE_TO_PURGE, "Falló clasificación de archivo temporal antiguo"
    print("[PASS] Test 4: Archivo temporal antiguo clasificado como SAFE_TO_PURGE")

    print("\n[ÉXITO] Todas las pruebas del motor de seguridad pasaron satisfactoriamente.\n")


def main():
    parser = argparse.ArgumentParser(description="AutoClean Buddy CLI & Harness")
    parser.add_argument("action", choices=["scan", "clean", "test"], help="Acción a realizar")
    parser.add_argument("--dry-run", action="store_true", default=True, help="Ejecutar en modo simulación")
    parser.add_argument("--days", type=int, default=7, help="Antigüedad mínima de archivos temporales (días)")
    parser.add_argument("--path", type=str, help="Directorio objetivo personalizado a escanear")
    parser.add_argument("--pro", action="store_true", help="Simular cuenta Buddy PRO (sin anuncios)")
    parser.add_argument("--simulate-ads", action="store_true", help="Simular eventos publicitarios de Google AdMob")
    args = parser.parse_args()

    print(BUDDY_BANNER)

    if args.action == "test":
        run_tests()
        return

    if args.pro:
        print("[ESTADO] Modo 'Buddy PRO' activado: Anuncios desactivados y acceso a Turbo Scan.")
    elif args.simulate_ads:
        print("[ADMOB] Banner Ad activo cargado: 'ca-app-pub-3940256099942544/6300978111'")

    if args.path:
        target_dirs = [Path(args.path)]
    else:
        user_temp = Path(os.environ.get("TEMP", os.environ.get("TMPDIR", "/tmp")))
        target_dirs = [user_temp]

    BuddyMascot.speak(f"Comenzando inspección en: {', '.join(str(d) for d in target_dirs)}", "searching")
    
    scanner = AutoCleanScanner(min_age_days=args.days)
    candidates = scanner.scan(target_dirs)

    total_bytes = sum(c["size_bytes"] for c in candidates if c["is_selected"])
    total_mb = total_bytes / (1024 * 1024)

    if not candidates:
        BuddyMascot.speak("¡Tu sistema está reluciente! No encontré archivos residuales que requieran limpieza.", "done")
        return

    BuddyMascot.speak(
        f"Inspección completada. He identificado {len(candidates)} elementos candidatos, "
        f"con un total estimado de {total_mb:.2f} MB liberables.",
        "happy"
    )

    print(f"{'CATEGORÍA':<15} | {'RIESGO':<18} | {'TAMAÑO (KB)':<12} | {'RUTA'}")
    print("-" * 80)
    for item in candidates[:15]:
        risk_name = "SEGURO" if item["risk_level"] == 0 else "REVISIÓN"
        size_kb = item["size_bytes"] / 1024
        short_path = item["path"][-50:] if len(item["path"]) > 50 else item["path"]
        print(f"{item['category']:<15} | {risk_name:<18} | {size_kb:>10.1f} KB | ...{short_path}")

    if len(candidates) > 15:
        print(f"... y {len(candidates) - 15} elementos más.")

    if args.action == "clean":
        if args.dry_run:
            BuddyMascot.speak(
                f"[MODO SEGURO / DRY-RUN] Simulación exitosa. Se habrían liberado {total_mb:.2f} MB sin alterar el disco.",
                "done"
            )
        if not args.pro and args.simulate_ads:
            print("\n[ADMOB] Mostrando anuncio intersticial tras ciclo de limpieza (ca-app-pub-3940256099942544/1033173712)...")


if __name__ == "__main__":
    main()
