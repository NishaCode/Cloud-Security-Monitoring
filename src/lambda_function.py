import json
import logging

logger = logging.getLogger()
logger.setLevel(logging.INFO)

def lambda_handler(event, context):
    logger.info("Received security event: " + json.dumps(event))
    
    source = event.get("source")
    detail_type = event.get("detail-type")
    
    # 1. Suspicious Activity Monitoring (GuardDuty)
    if source == "aws.guardduty" and detail_type == "GuardDuty Finding":
        finding = event.get("detail", {})
        title = finding.get("title", "Unknown GuardDuty Finding")
        severity = finding.get("severity", "Unknown")
        description = finding.get("description", "")
        
        logger.error(f"SECURITY ALERT - GuardDuty Finding: {title} (Severity: {severity})")
        logger.error(f"Description: {description}")
        
    # 2. Failed Login Alerts (CloudTrail -> EventBridge)
    elif source == "aws.signin" and detail_type == "AWS Console Sign In via CloudTrail":
        detail = event.get("detail", {})
        user_identity = detail.get("userIdentity", {})
        user_name = user_identity.get("userName", "Unknown User")
        source_ip = detail.get("sourceIPAddress", "Unknown IP")
        
        logger.error(f"SECURITY ALERT - Failed Console Login Attempt")
        logger.error(f"User: {user_name}, Source IP: {source_ip}")
        
    # 3. Misconfiguration Detection (S3 Bucket Monitoring via CloudTrail)
    elif source == "aws.s3" and detail_type == "AWS API Call via CloudTrail":
        detail = event.get("detail", {})
        event_name = detail.get("eventName", "Unknown API Call")
        bucket_name = detail.get("requestParameters", {}).get("bucketName", "Unknown Bucket")
        user_identity = detail.get("userIdentity", {}).get("userName", "Unknown User")
        
        logger.error(f"SECURITY ALERT - S3 Misconfiguration Detected: {event_name}")
        logger.error(f"User: {user_identity}, Bucket: {bucket_name}")
        
    else:
        logger.warning(f"Received an unknown event type from source: {source}")
        
    return {
        'statusCode': 200,
        'body': json.dumps('Event processed successfully')
    }
