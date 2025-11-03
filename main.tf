resource "aws_key_pair" "authentication_key" {
  key_name   = "${var.project_name}-${var.project_environment}"
  public_key = file("mykey.pub")

  tags = {
    "Name" = "${var.project_name}-${var.project_environment}"
  }
}

resource "aws_security_group" "webserver_access" {
  name        = "${var.project_name}-${var.project_environment}-webserver"
  description = "${var.project_name}-${var.project_environment}-webserver"

  ingress {
    from_port        = 80
    to_port          = 80
    protocol         = "tcp"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }

  ingress {
    from_port        = 443
    to_port          = 443
    protocol         = "tcp"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }

  egress {
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }
}


resource "aws_instance" "webserver" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  key_name               = aws_key_pair.authentication_key.key_name
  vpc_security_group_ids = [aws_security_group.webserver_access.id]
  user_data              = file("setup.sh")
  tags = {
    "Name"        = "webserver-${var.project_name}-${var.project_environment}"
    "Project"     = var.project_name
    "Environment" = var.project_environment
  }
}


# Allocating New Elastic Ip For Webserver.
resource "aws_eip" "webserver" {
  domain = "vpc"
}


# Associating Eip To Webserver
resource "aws_eip_association" "webserver" {
  instance_id    = aws_instance.webserver.id
  allocation_id  = aws_eip.webserver.id
}


# Adding Route53 Record
resource "aws_route53_record" "webserver" {
  zone_id = data.aws_route53_zone.domain.zone_id
  name    = "${var.webserver_hostname}.${var.domain_name}"
  type    = "A"
  ttl     = 5
  records = [ aws_eip.webserver.public_ip ]
}

