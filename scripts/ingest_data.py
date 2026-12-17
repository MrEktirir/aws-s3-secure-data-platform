import subprocess
from pathlib import Path

import boto3


ROOT_DIR = Path(__file__).resolve().parent.parent
DATA_DIR = ROOT_DIR / "data"

PROFILE = "s3-secure-platform"


def get_bucket_name():
    return subprocess.check_output(
        ["terraform", "output", "-raw", "bucket_name"],
        cwd=ROOT_DIR / "infrastructure",
        text=True
    ).strip()


def main():
    session = boto3.Session(profile_name=PROFILE)
    s3 = session.client("s3")

    bucket = get_bucket_name()

    for file_path in sorted(DATA_DIR.rglob("*.csv")):
        object_key = file_path.relative_to(DATA_DIR).as_posix()

        s3.upload_file(
            str(file_path),
            bucket,
            object_key,
            ExtraArgs={
                "ContentType": "text/csv"
            }
        )

        print(f"Uploaded: {object_key}")


if __name__ == "__main__":
    main()