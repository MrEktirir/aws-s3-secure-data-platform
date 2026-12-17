import boto3
from botocore.config import Config

REGION = "eu-central-1"

session = boto3.Session(profile_name="finance-test")

sts = session.client("sts", region_name=REGION)
account_id = sts.get_caller_identity()["Account"]

access_point_arn = (
    f"arn:aws:s3:{REGION}:{account_id}:"
    "accesspoint/secure-platform-finance"
)

s3 = session.client(
    "s3",
    region_name=REGION,
    config=Config(signature_version="s3v4")
)

url = s3.generate_presigned_url(
    ClientMethod="get_object",
    Params={
        "Bucket": access_point_arn,
        "Key": "finance/transactions.csv"
    },
    ExpiresIn=300
)

print(url)