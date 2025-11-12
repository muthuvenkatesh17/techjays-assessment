terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
  
  # Use LocalStack endpoints
  endpoints {
    cloudwatch = "http://localhost:4566"
  }
  
  # LocalStack credentials
  access_key = "test"
  secret_key = "test"
  
  skip_credentials_validation = true
  skip_metadata_api_check    = true
  skip_requesting_account_id = true
}

# CloudWatch Dashboard
resource "aws_cloudwatch_dashboard" "main" {
  dashboard_name = "${var.project_name}-dashboard"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6

        properties = {
          metrics = [
            ["AWS/Lambda", "Invocations", "FunctionName", "user-service"],
            ["AWS/Lambda", "Invocations", "FunctionName", "product-service"],
            ["AWS/Lambda", "Invocations", "FunctionName", "order-service"]
          ]
          period = 300
          stat   = "Sum"
          region = var.aws_region
          title  = "Lambda Function Invocations"
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 0
        width  = 12
        height = 6

        properties = {
          metrics = [
            ["AWS/Lambda", "Errors", "FunctionName", "user-service"],
            ["AWS/Lambda", "Errors", "FunctionName", "product-service"],
            ["AWS/Lambda", "Errors", "FunctionName", "order-service"]
          ]
          period = 300
          stat   = "Sum"
          region = var.aws_region
          title  = "Lambda Function Errors"
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 6
        width  = 12
        height = 6

        properties = {
          metrics = [
            ["AWS/ApiGateway", "Count", "ApiName", var.project_name],
            ["AWS/ApiGateway", "4XXError", "ApiName", var.project_name],
            ["AWS/ApiGateway", "5XXError", "ApiName", var.project_name]
          ]
          period = 300
          stat   = "Sum"
          region = var.aws_region
          title  = "API Gateway Requests"
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 6
        width  = 12
        height = 6

        properties = {
          metrics = [
            ["AWS/ApiGateway", "Latency", "ApiName", var.project_name],
            ["AWS/ApiGateway", "IntegrationLatency", "ApiName", var.project_name]
          ]
          period = 300
          stat   = "Average"
          region = var.aws_region
          title  = "API Gateway Latency"
        }
      }
    ]
  })
}

# CloudWatch Alarms
resource "aws_cloudwatch_metric_alarm" "lambda_errors" {
  alarm_name          = "${var.project_name}-lambda-errors"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name        = "Errors"
  namespace          = "AWS/Lambda"
  period            = "300"
  statistic         = "Sum"
  threshold         = "1"
  alarm_description = "This metric monitors lambda function errors"
  alarm_actions     = []  # Add SNS topic ARN here for notifications

  dimensions = {
    FunctionName = "user-service"
  }
}

resource "aws_cloudwatch_metric_alarm" "api_latency" {
  alarm_name          = "${var.project_name}-api-latency"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name        = "Latency"
  namespace          = "AWS/ApiGateway"
  period            = "300"
  statistic         = "Average"
  threshold         = "1000"  # 1 second
  alarm_description = "This metric monitors API Gateway latency"
  alarm_actions     = []  # Add SNS topic ARN here for notifications

  dimensions = {
    ApiName = var.project_name
  }
}

# Log Groups
resource "aws_cloudwatch_log_group" "lambda_logs" {
  for_each = toset(["user-service", "product-service", "order-service"])

  name              = "/aws/lambda/${each.value}"
  retention_in_days = 7
}
