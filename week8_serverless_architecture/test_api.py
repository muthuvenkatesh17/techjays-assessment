import requests
import json

def test_api():
    BASE_URL = f"http://localhost:4566/restapis/7oyoxuq3qa/dev/_user_request_"
    
    print("\n=== Testing API Endpoints ===\n")
    
    # Test 1: Create User
    print("Test 1: Creating a new user...")
    test_user = {
        "user_id": "2",
        "name": "Jane Doe",
        "email": "jane@example.com"
    }
    
    try:
        response = requests.post(
            f"{BASE_URL}/users",
            json=test_user,
            headers={"Content-Type": "application/json"}
        )
        print(f"Status Code: {response.status_code}")
        print(f"Response: {json.dumps(response.json(), indent=2)}")
    except Exception as e:
        print(f"Error: {str(e)}")
    
    # Test 2: Get Users
    print("\nTest 2: Getting all users...")
    try:
        response = requests.get(f"{BASE_URL}/users")
        print(f"Status Code: {response.status_code}")
        print(f"Response: {json.dumps(response.json(), indent=2)}")
    except Exception as e:
        print(f"Error: {str(e)}")

if __name__ == "__main__":
    test_api()
