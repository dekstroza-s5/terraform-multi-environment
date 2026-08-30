variable "environment" { type = string }
variable "instance_count" { type = number }
variable "instance_type" { type = string }
variable "subnet_ids" { type = list(string) }
variable "ami_id" { type = string }

resource "aws_instance" "app" {
  count         = var.instance_count
  ami           = var.ami_id
  instance_type = var.instance_type
  subnet_id     = var.subnet_ids[count.index % length(var.subnet_ids)]
  metadata_options { http_tokens = "required" }
  root_block_device { encrypted = true; volume_type = "gp3" }
  tags = {Name = "${var.environment}-app-${count.index + 1}", Environment = var.environment, ManagedBy = "terraform"}
}
output "instance_ids" { value = aws_instance.app[*].id }
