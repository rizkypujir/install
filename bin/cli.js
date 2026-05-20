#!/usr/bin/env node
/**
 * miner-env-setup CLI
 * Detects OS and runs appropriate setup script.
 */
const { execSync } = require('child_process');
const path = require('path');
const os = require('os');

const platform = os.platform();

if (platform === 'linux' || platform === 'darwin') {
  const script = path.join(__dirname, '..', 'setup.sh');
  execSync(`bash "${script}"`, { stdio: 'inherit' });
} else if (platform === 'win32') {
  const script = path.join(__dirname, '..', 'setup.ps1');
  execSync(`powershell -ExecutionPolicy Bypass -File "${script}"`, { stdio: 'inherit' });
} else {
  console.error('Unsupported platform:', platform);
  process.exit(1);
}
