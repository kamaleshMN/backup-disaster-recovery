import boto3
import datetime

s3 = boto3.client('s3')

SOURCE_BUCKET = 'source-backup-bucket'
DEST_BUCKET = 'disaster-recovery-backup-bucket'

def lambda_handler(event, context):

    objects = s3.list_objects_v2(Bucket=SOURCE_BUCKET)

    if 'Contents' not in objects:
        print("No files found.")
        return

    for obj in objects['Contents']:

        source_key = obj['Key']

        backup_key = f"backup-{datetime.datetime.now()}-{source_key}"

        copy_source = {
            'Bucket': SOURCE_BUCKET,
            'Key': source_key
        }

        s3.copy_object(
            CopySource=copy_source,
            Bucket=DEST_BUCKET,
            Key=backup_key
        )

        print(f"Backed up: {source_key}")

    return {
        'statusCode': 200,
        'body': 'Backup completed successfully'
    }
