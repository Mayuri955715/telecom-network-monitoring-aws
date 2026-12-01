# AWS Telecom Network Monitoring and Incident Alerting

## Project Overview

This project demonstrates an AWS-based telecom network monitoring platform designed to monitor application availability, backend health, HTTP status codes, and endpoint response times.

It uses Terraform to provision AWS infrastructure and Prometheus, Grafana, and Blackbox Exporter to monitor the application endpoints and detect service failures.

## Architecture

- AWS VPC with public and private subnets.
- Public EC2 instance running Nginx as a reverse proxy and NAT instance.
- Two private EC2 instances running Apache web servers.
- Amazon EBS gp3 volume attached to the Nginx EC2 instance and mounted at `/data`.
- Kubernetes-based monitoring stack running locally through Docker Desktop.
- Prometheus collects endpoint health metrics.
- Blackbox Exporter performs HTTP health checks.
- Grafana displays monitoring dashboards.
- Prometheus alert rules detect Nginx and backend failures.

## Technologies Used

- AWS EC2, VPC, Subnets, Security Groups, EBS
- Terraform
- Ubuntu Linux
- Nginx
- Apache
- Kubernetes
- Docker Desktop
- Prometheus
- Grafana
- Blackbox Exporter
- Git and GitHub

## Monitoring Features

- Nginx endpoint availability monitoring.
- Independent health checks for both Apache backends.
- HTTP status code monitoring.
- Endpoint response-time monitoring.
- Grafana monitoring dashboard.
- Prometheus alert rules for service failures.
- Backend failure and recovery testing.
- Grafana dashboard for visualizing telecom infrastructure and application health metrics.
- Dashboard exported as JSON and stored in the `grafana/` directory for backup and reuse.
- AWS CloudWatch alarm configured to monitor EC2 CPU utilization.
- SNS email subscription configured to receive CloudWatch alarm notifications.
- Prometheus alert rules configured to detect Nginx and backend service failures.
- Alertmanager used to manage active alerts and track service recovery.

## Project Structure

- `ec2.tf` – EC2 infrastructure.
- `network.tf` – Network configuration.
- `security.tf` – Security groups.
- `ebs.tf` – EBS volume and attachment.
- `provider.tf` – Terraform AWS provider.
- `variables.tf` – Terraform variables.
- `blackbox/` – Blackbox Exporter, probes, service, deployment, and alert configurations.

## How Monitoring Works

1. Blackbox Exporter sends HTTP requests to the AWS Nginx endpoint.
2. Nginx forwards application traffic to the private Apache backends.
3. Prometheus collects health-check metrics every 30 seconds.
4. Grafana visualizes endpoint availability and response times.
5. Prometheus alert rules detect service failures.

## Testing

Stopped an Apache backend to simulate a service outage.

Verified that Prometheus detected the backend failure and reported `probe_success = 0`.

Restarted Apache and verified recovery with `probe_success = 1`.

## Learning Outcomes

- AWS infrastructure provisioning using Terraform.
- Public and private subnet architecture.
- Nginx reverse proxy and backend routing.
- EBS provisioning and persistent mounting.
- Kubernetes-based monitoring deployment.
- Prometheus metrics and alert rules.
- Grafana dashboard creation.
- Troubleshooting service failures.

## Disclaimer

This is a hands-on learning project built using AWS and a local Kubernetes monitoring environment. It is not a production telecom deployment.

## HTTPS Configuration

- Configured HTTPS on the public Nginx server using SSL/TLS.
- Generated a self-signed SSL certificate using OpenSSL.
- Configured Nginx to listen on port 443.
- Enabled public HTTPS access through the AWS Security Group.
- Verified HTTPS connectivity and both backend health endpoints using curl.

Note: The self-signed certificate is intended for learning and testing. Production environments should use certificates issued by a trusted Certificate Authority.

## Alert Failure and Recovery Validation

- Stopped Apache on Backend 1 to simulate a service outage.
- Verified that Prometheus detected the failure (`probe_success = 0`).
- Confirmed that the `TelecomBackend1Down` alert entered Firing state.
- Restarted Apache on Backend 1.
- Verified that the backend recovered (`probe_success = 1`).
- Confirmed that the alert returned to Inactive state.
