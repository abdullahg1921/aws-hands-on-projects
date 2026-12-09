#!/bin/bash
# Automate Java 17 & Jenkins installation on Ubuntu (EC2 User-Data ready)
set -euo pipefail

echo "[1/4] Updating system packages..."
sudo apt-get update -y

echo "[2/4] Installing Java 17 (Required for modern Jenkins)..."
sudo apt-get install -y fontconfig openjdk-17-jre

echo "[3/4] Adding Jenkins official GPG key & repository..."
sudo mkdir -p /etc/apt/keyrings
sudo wget -O /etc/apt/keyrings/jenkins-keyring.asc \
  https://pkg.jenkins.io/debian-stable/jenkins.io-2023.key

echo "deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" | \
  sudo tee /etc/apt/sources.list.d/jenkins.list > /dev/null

echo "[4/4] Installing and starting Jenkins..."
sudo apt-get update -y
sudo apt-get install -y jenkins
sudo systemctl enable --now jenkins

echo "Jenkins installation complete. Service status:"
sudo systemctl is-active jenkins
