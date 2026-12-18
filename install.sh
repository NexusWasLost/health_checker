#!/bin/bash

echo "Installing health checker, Please wait..."

mkdir -p "/usr/local/bin/health_checker" 
cp ./health.sh "/usr/local/bin/health_checker"
cp ./logrotate/health_checker_lr_conf /etc/logrotate.d/

chmod +x "/usr/local/bin/health_checker/health.sh"

cp ./systemd/health_checker.service /etc/systemd/system/
cp ./systemd/health_checker.timer /etc/systemd/system/

systemctl daemon-reload
systemctl start health_checker.service
systemctl enable --now health_checker.timer

echo "Health checker installed successfully !"
