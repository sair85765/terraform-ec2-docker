output "instance_id" {
  value = aws_instance.docker_host.id
}

output "public_ip" {
  value = aws_instance.docker_host.public_ip
}

output "http_url" {
  value = "http://${aws_instance.docker_host.public_ip}"
}

output "ssh_command" {
  value = "ssh -i <your-key>.pem ec2-user@${aws_instance.docker_host.public_ip}"
}
