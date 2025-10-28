// Service Worker entry point for Manifest V3
// This file replaces background.html

// Import all required scripts in order
// Note: importScripts is synchronous in Service Workers
try {
  importScripts(
    'lib/FileSaver/FileSaver.min.js',
    'js/omega_debug.js',
    'js/background_preload.js',
    'js/omega_pac.min.js',
    'js/omega_target.min.js',
    'js/omega_target_chromium_extension.min.js',
    'img/icons/draw_omega.js',
    'js/background.js'
  );
  
  console.log('SwitchyOmega Service Worker loaded successfully');
} catch (error) {
  console.error('Error loading Service Worker scripts:', error);
}
