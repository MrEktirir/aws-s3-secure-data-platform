import boto3
from botocore.exceptions import ClientError

REGION = "eu-central-1"

DEPARTMENTS = [
    "sales",
    "finance",
    "hr",
    "analytics"
]

OBJECTS = {
    "sales": "sales/orders.csv",
    "finance": "finance/transactions.csv",
    "hr": "hr/employees.csv",
    "analytics": "analytics/sales_summary.csv"
}


def expected_access(role, department, operation):
    if role == department:
        return True

    if role == "analytics":
        if department == "sales" and operation == "READ":
            return True

    return False


def get_account_id():
    session = boto3.Session(
        profile_name="s3-secure-platform"
    )

    sts = session.client("sts", region_name=REGION)

    return sts.get_caller_identity()["Account"]


def create_s3_client(role):
    session = boto3.Session(
        profile_name=f"{role}-test"
    )

    return session.client(
        "s3",
        region_name=REGION
    )


def get_access_point_arn(role, account_id):
    return (
        f"arn:aws:s3:{REGION}:{account_id}:"
        f"accesspoint/secure-platform-{role}"
    )


def test_read(s3, access_point, department):
    response = s3.get_object(
        Bucket=access_point,
        Key=OBJECTS[department]
    )

    with response["Body"] as body:
        body.read()


def test_write(s3, access_point, role, department):
    s3.put_object(
        Bucket=access_point,
        Key=f"{department}/security-tests/{role}-write-test.txt",
        Body=f"Security test from {role}".encode("utf-8"),
        ContentType="text/plain"
    )


def execute_test(s3, access_point, role, department, operation):
    expected = expected_access(role, department, operation)

    try:
        if operation == "READ":
            test_read(s3, access_point, department)

        elif operation == "WRITE":
            test_write(s3, access_point, role, department)

        else:
            raise ValueError(f"Unknown operation: {operation}")

        actual = True
        error = None

    except ClientError as exc:
        error = exc.response["Error"]["Code"]

        if error == "AccessDenied":
            actual = False
        else:
            actual = None

    except Exception as exc:
        actual = None
        error = type(exc).__name__

    if actual is None:
        status = "ERROR"
    elif expected == actual:
        status = "PASS"
    else:
        status = "FAIL"

    return {
        "role": role,
        "department": department,
        "operation": operation,
        "expected": expected,
        "actual": actual,
        "status": status,
        "error": error
    }


def run_security_tests():
    account_id = get_account_id()
    results = []

    for role in DEPARTMENTS:
        s3 = create_s3_client(role)
        access_point = get_access_point_arn(role, account_id)

        for department in DEPARTMENTS:
            for operation in ["READ", "WRITE"]:
                result = execute_test(
                    s3,
                    access_point,
                    role,
                    department,
                    operation
                )

                results.append(result)

    return results


def print_report(results):
    print("\nSECURITY TEST REPORT\n")

    for result in results:
        expected = "ALLOW" if result["expected"] else "DENY"

        if result["actual"] is None:
            actual = "ERROR"
        else:
            actual = "ALLOW" if result["actual"] else "DENY"

        print(
            f'{result["role"]:10} | '
            f'{result["department"]:10} | '
            f'{result["operation"]:5} | '
            f'Expected: {expected:5} | '
            f'Actual: {actual:5} | '
            f'{result["status"]:5} | '
            f'{result["error"] or "-"}'
        )

    print("\nSUMMARY")

    for status in ["PASS", "FAIL", "ERROR"]:
        count = sum(
            result["status"] == status
            for result in results
        )

        print(f"{status}: {count}")

    print(f"TOTAL: {len(results)}")


if __name__ == "__main__":
    print("Starting security tests...", flush=True)

    results = run_security_tests()
    print_report(results)

    if any(result["status"] != "PASS" for result in results):
        raise SystemExit(1)