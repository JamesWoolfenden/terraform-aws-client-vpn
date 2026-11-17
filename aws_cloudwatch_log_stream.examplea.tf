resource "aws_cloudwatch_log_stream" "examplea" {
  name           = "connection-logs"
  log_group_name = aws_cloudwatch_log_group.examplea.name
}
