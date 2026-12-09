
import urllib.request
import ssl
import sys

# Wisecow HTTPS URL
URL = "https://host.docker.internal:8443"

print("=================================")
print("   APPLICATION HEALTH CHECKER")
print("=================================")

try:
    # Local self-signed certificate ko allow karo
    context = ssl._create_unverified_context()

    # Application ko HTTP request bhejo
    response = urllib.request.urlopen(
        URL,
        context=context,
        timeout=5
    )

    status_code = response.status

    if status_code == 200:
        print("Application Status: HEALTHY")
        print("HTTP Status Code:", status_code)
    else:
        print("Application Status: UNHEALTHY")
        print("HTTP Status Code:", status_code)
        sys.exit(1)

except Exception as error:
    print("Application Status: UNHEALTHY")
    print("Error:", error)
    sys.exit(1)

print("Health check completed.")
