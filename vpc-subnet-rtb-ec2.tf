#creating VPC
resource "aws_vpc" "TerraVpc" {
  cidr_block       = "10.0.0.0/16"
  instance_tenancy = "default"
    enable_dns_hostnames = "true"
  tags = {
    Name = "Prod-VPC"
  }
}

#creating subnets
resource "aws_subnet" "Pubsub" {
  vpc_id     = aws_vpc.TerraVpc.id     # passing of VPC id via interpolation
  cidr_block = "10.0.1.0/24"
  availability_zone = "ap-south-1a"
    map_public_ip_on_launch = "true"
    enable_resource_name_dns_a_record_on_launch = "true"
  tags = {
    Name = "Public-Subnet"
  }
}

resource "aws_subnet" "Prisub" {
  vpc_id     = aws_vpc.TerraVpc.id     # passing of VPC id via interpolation
  cidr_block = "10.0.2.0/24"
  availability_zone = "ap-south-1a"
    map_public_ip_on_launch = "false"
    enable_resource_name_dns_a_record_on_launch = "true"
  tags = {
    Name = "Private-Subnet"
  }
}

#creating Internet Gateway
resource "aws_internet_gateway" "Igw" {
  vpc_id = aws_vpc.TerraVpc.id         # passing of VPC id via interpolation
  tags = {
    Name = "Pub-IGW"
  }
}

#creating route tables
resource "aws_route_table" "PubRTB" {
  vpc_id = aws_vpc.TerraVpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.Igw.id
  }
  route {
    cidr_block = "10.0.0.0/16"
    gateway_id = "local"
  }
  tags = {
    Name = "Public-RTB"
  }
}

resource "aws_route_table" "PriRTB" {
  vpc_id = aws_vpc.TerraVpc.id

   route {
    cidr_block = "10.0.0.0/16"
    gateway_id = "local"
  }
  tags = {
    Name = "Private-RTB"
  }
}

#subnet association
resource "aws_route_table_association" "PubRTBassociation" {
  subnet_id      = aws_subnet.Pubsub.id
  route_table_id = aws_route_table.PubRTB.id
}

resource "aws_route_table_association" "PriRTBassociation" {
  subnet_id      = aws_subnet.Prisub.id
  route_table_id = aws_route_table.PriRTB.id
}

# Creating KeyPair
resource "aws_key_pair" "awsterraformkey" {
  key_name   = "aws-terraform-key"
  public_key = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQC4icxCnqA6x0sb/eADzGwkQ0eG4d2kZ97K3pNPHlFHi0IZlBvlIrYbqZIRLohCdOTQscKk7UuGB2weWPBy2Otkox13WfFjnI7WEIRccaixRh5pOBO+9QhxaZk9inE6FJ5r2dZHJCOB255XyrTtPwGWoQdNrNpb8Iw2v1r/TX3lqtgdOIRQU6mnpecxZr43U2HlgCyDCVz6meAbOQTOHp9RtUrL95q1MctERfUMEK1vaRIpFMYcgo1JrTg82U1d1Cw0aUlKTurS7S9B2ucaHzcdKeID6i/ekGQXKtTHP2W3D5wy2OieDhZ+DxnU/2xwvPWEbkWdcwUJ8HvWoww9v9H4chJwDWtxyMefDczphTbH5B2N+aw5X95nOo4XlgsQftfuatjd60CqLcIorw+ZCjSAQSFVuFdahdLJRV8NkoQ2wfLCRuFlbnVE1i6SIwdfh23es+pPAPIXMj2pBh4+K5AtTCCCVmGrguPOKCWE3WmrcZNGyq02kRqIx690YF6kEnCe7HhcCGunk169i7l46I/dBDw2cvXgvGTHFAs35AMw87bSGJH3gqof5F6X6Oyc14ZH/rsTmgP6DbtWjZoZ5rhFI9Frj5QSGzjQlU3bQk0eYAlQhbFI729eChwZLxaYzzYxaf+0e6OzfEPCT3PfKXDYfR9DzaNMyTG8jno2JO0YUQ== chinna@CB"
}

#Creating SG
resource "aws_security_group" "SG" {
  name        = "Terra-SG"
  description = "Allow TLS inbound traffic and all outbound traffic"
  vpc_id      = aws_vpc.TerraVpc.id

  tags = {
    Name = "Terra-SG"
  }
}

resource "aws_vpc_security_group_ingress_rule" "https" {
  security_group_id = aws_security_group.SG.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  ip_protocol       = "tcp"
  to_port           = 443
}

resource "aws_vpc_security_group_ingress_rule" "http" {
  security_group_id = aws_security_group.SG.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
}

resource "aws_vpc_security_group_ingress_rule" "ssh" {
  security_group_id = aws_security_group.SG.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}

resource "aws_vpc_security_group_ingress_rule" "rdp" {
  security_group_id = aws_security_group.SG.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 3389
  ip_protocol       = "tcp"
  to_port           = 3389
}

resource "aws_vpc_security_group_egress_rule" "all-ipv4" {
  security_group_id = aws_security_group.SG.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # semantically equivalent to all ports
}

# Creating EC2 Instances
resource "aws_instance" "Pub-server" {
    ami = "ami-01b6d88af12965bb6"
    instance_type = "t3.micro"
    key_name = "aws-terraform-key"
    subnet_id = aws_subnet.Pubsub.id
    iam_instance_profile = "ec2-ssm"
    vpc_security_group_ids = [aws_security_group.SG.id]
  
    tags = {
    Name = "Public-Server"
    Created = "by-Terraform"
  }
   }
