

# Public EC2 instance: Nginx + NAT

resource "aws_instance" "nginx" {
  ami                    = "ami-084df9e6ad4622caf"
  instance_type          = "t3.micro"
  subnet_id              = data.aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.nginx.id]
  key_name               = "terraform-ansible-key"

  associate_public_ip_address = true

  # Required because this instance will forward traffic
  # from the private subnet to the internet.
  source_dest_check = false

  user_data = <<-EOF
    #!/bin/bash
    set -eux

    apt-get update
    DEBIAN_FRONTEND=noninteractive apt-get install -y iptables

    cat > /usr/local/sbin/configure-nat.sh <<'SCRIPT'
    #!/bin/bash
    set -e
    IFACE=$(ip -o -4 route show to default | awk '{print $5; exit}')

    sysctl -w net.ipv4.ip_forward=1

    iptables -t nat -C POSTROUTING \
      -s 10.0.2.0/24 -o "$IFACE" -j MASQUERADE 2>/dev/null || \
    iptables -t nat -A POSTROUTING \
      -s 10.0.2.0/24 -o "$IFACE" -j MASQUERADE

    iptables -C FORWARD -s 10.0.2.0/24 -o "$IFACE" -j ACCEPT 2>/dev/null || \
    iptables -A FORWARD -s 10.0.2.0/24 -o "$IFACE" -j ACCEPT

    iptables -C FORWARD -d 10.0.2.0/24 -i "$IFACE" \
      -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT 2>/dev/null || \
    iptables -A FORWARD -d 10.0.2.0/24 -i "$IFACE" \
      -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
    SCRIPT

    chmod +x /usr/local/sbin/configure-nat.sh

    echo 'net.ipv4.ip_forward=1' > /etc/sysctl.d/99-nat.conf

    cat > /etc/systemd/system/nat-rules.service <<'SERVICE'
    [Unit]
    Description=Configure NAT forwarding
    After=network-online.target
    Wants=network-online.target

    [Service]
    Type=oneshot
    ExecStart=/usr/local/sbin/configure-nat.sh
    RemainAfterExit=yes

    [Install]
    WantedBy=multi-user.target
    SERVICE

    systemctl enable --now nat-rules.service
  EOF

  tags = {
    Name    = "telecom-nginx-server"
    Project = "telecom-monitoring"
  }
}

# Allow private subnet traffic to reach the NAT instance

# Give private subnet instances outbound internet access
resource "aws_route" "private_internet" {
  route_table_id         = aws_route_table.private.id
  destination_cidr_block = "0.0.0.0/0"
  network_interface_id   = aws_instance.nginx.primary_network_interface_id
}

# Private Apache backend server 1

resource "aws_instance" "apache1" {
  ami                    = "ami-084df9e6ad4622caf"
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.private.id
  vpc_security_group_ids = [aws_security_group.backend.id]
  key_name               = "terraform-ansible-key"

  associate_public_ip_address = false

  user_data = <<-EOF
    #!/bin/bash
    apt-get update
    apt-get install -y apache2

    echo "Telecom Backend Server 1" > /var/www/html/index.html

    systemctl enable apache2
    systemctl start apache2
  EOF

  tags = {
    Name    = "telecom-apache-server-1"
    Project = "telecom-monitoring"
  }
}

# Private Apache backend server 2

resource "aws_instance" "apache2" {
  ami                    = "ami-084df9e6ad4622caf"
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.private.id
  vpc_security_group_ids = [aws_security_group.backend.id]
  key_name               = "terraform-ansible-key"

  associate_public_ip_address = false

  user_data = <<-EOF
    #!/bin/bash
    apt-get update
    apt-get install -y apache2

    echo "Telecom Backend Server 2" > /var/www/html/index.html

    systemctl enable apache2
    systemctl start apache2
  EOF

  tags = {
    Name    = "telecom-apache-server-2"
    Project = "telecom-monitoring"
  }
}
