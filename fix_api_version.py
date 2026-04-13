import re

with open('android/app/build.gradle', 'r') as f:
    text = f.read()

# Change compileSdk
text = re.sub(r'compileSdk\s*=\s*(flutter\.compileSdkVersion|\d+)', 'compileSdk = 35', text)
# Change targetSdk
text = re.sub(r'targetSdk\s*=\s*(flutter\.targetSdkVersion|\d+)', 'targetSdk = 35', text)
# Change versionCode
text = re.sub(r'versionCode = flutterVersionCode.toInteger\(\)', 'versionCode = 3', text)
text = re.sub(r'versionName = flutterVersionName', 'versionName = "1.0.2"', text)


with open('android/app/build.gradle', 'w') as f:
    f.write(text)
print("Updated API Level 35 and Version = 3")
