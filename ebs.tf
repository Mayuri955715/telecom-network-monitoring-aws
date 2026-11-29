resource "aws_ebs_volume" "telecom_data" {
  availability_zone = var.availability_zone
  size              = 8
  type              = "gp3"

  tags = {
    Name    = "telecom-nginx-data"
    Project = "telecom-monitoring"
  }
}

resource "aws_volume_attachment" "telecom_data_attachment" {
  device_name = "/dev/sdf"
  volume_id   = aws_ebs_volume.telecom_data.id
  instance_id = aws_instance.nginx.id
}
