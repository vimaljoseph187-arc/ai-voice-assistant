#!/bin/bash

echo "🔍 Fixing device_apps namespace issue..."
echo "========================================"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ️ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️ $1${NC}"
}

# Get the project root directory
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
print_info "Project root: $PROJECT_ROOT"

# Run flutter pub get first to ensure packages are downloaded
print_info "Running flutter pub get..."
flutter pub get

# Common paths where device_apps might be located
CACHE_PATHS=(
    "$HOME/.pub-cache/hosted/pub.dev/device_apps-2.0.0/android/build.gradle"
    "$HOME/.pub-cache/hosted/pub.dartlang.org/device_apps-2.0.0/android/build.gradle"
    "$HOME/.pub-cache/hosted/pub.dev/device_apps-2.2.0/android/build.gradle"
    "$HOME/.pub-cache/hosted/pub.dartlang.org/device_apps-2.2.0/android/build.gradle"
    "$PROJECT_ROOT/.pub-cache/hosted/pub.dev/device_apps-2.0.0/android/build.gradle"
    "$PROJECT_ROOT/.pub-cache/hosted/pub.dartlang.org/device_apps-2.0.0/android/build.gradle"
)

# Find device_apps build.gradle
FOUND_PATH=""
for path in "${CACHE_PATHS[@]}"; do
    if [ -f "$path" ]; then
        FOUND_PATH="$path"
        print_success "Found device_apps at: $FOUND_PATH"
        break
    fi
done

# If not found in common paths, try to find it
if [ -z "$FOUND_PATH" ]; then
    print_info "Searching for device_apps in pub-cache..."
    
    # Search in pub-cache
    SEARCH_RESULT=$(find "$HOME/.pub-cache/hosted" -path "*/device_apps-*/android/build.gradle" 2>/dev/null | head -1)
    
    if [ -n "$SEARCH_RESULT" ]; then
        FOUND_PATH="$SEARCH_RESULT"
        print_success "Found device_apps at: $FOUND_PATH"
    else
        print_error "Could not find device_apps build.gradle"
        print_info "Available packages in pub-cache:"
        ls -la "$HOME/.pub-cache/hosted/pub.dev/" 2>/dev/null | grep device_apps
        exit 1
    fi
fi

# Check if we can write to the file
if [ ! -w "$FOUND_PATH" ]; then
    print_warning "No write permission for: $FOUND_PATH"
    print_info "Trying with sudo..."
    SUDO_CMD="sudo"
else
    SUDO_CMD=""
fi

# Create backup
BACKUP_PATH="${FOUND_PATH}.backup.$(date +%Y%m%d_%H%M%S)"
print_info "Creating backup at: $BACKUP_PATH"
$SUDO_CMD cp "$FOUND_PATH" "$BACKUP_PATH"

# Check if namespace already exists
if grep -q "namespace " "$FOUND_PATH"; then
    print_warning "Namespace already exists in device_apps build.gradle"
    print_info "Current namespace configuration:"
    grep -A 3 "namespace " "$FOUND_PATH"
    
    read -p "Do you want to replace it? (y/n): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        print_info "Exiting without changes"
        exit 0
    fi
fi

# Create the fixed content
print_info "Fixing device_apps build.gradle..."

# Create a temporary file
TMP_FILE=$(mktemp)

# Read the original content and add namespace
awk '
BEGIN { 
    namespace_added = 0 
    in_android_block = 0
}
/^group / { 
    print $0
    if (!namespace_added) {
        print ""
        print "android {"
        print "    namespace \"com.example.device_apps\""
        print "}"
        namespace_added = 1
    }
    next
}
/^android {/ { in_android_block = 1 }
/in_android_block == 1 && /namespace/ { namespace_added = 1 }
{ print $0 }
' "$FOUND_PATH" > "$TMP_FILE"

# Replace original file
$SUDO_CMD mv "$TMP_FILE" "$FOUND_PATH"

# Verify the fix
if grep -q "namespace \"com.example.device_apps\"" "$FOUND_PATH"; then
    print_success "✅ Successfully added namespace to device_apps build.gradle"
else
    print_error "❌ Failed to add namespace"
    
    # Alternative approach: Add namespace directly after the group line
    print_info "Trying alternative approach..."
    
    # Create another temporary file
    TMP_FILE2=$(mktemp)
    
    # Alternative fix: Insert namespace right after group line
    sed "s/^group .*/&\n\nandroid {\n    namespace \"com.example.device_apps\"\n}/" "$FOUND_PATH" > "$TMP_FILE2"
    
    $SUDO_CMD mv "$TMP_FILE2" "$FOUND_PATH"
    
    if grep -q "namespace \"com.example.device_apps\"" "$FOUND_PATH"; then
        print_success "✅ Successfully added namespace with alternative method"
    else
        print_error "❌ All attempts failed. Please check manually."
        exit 1
    fi
fi

# Show the modified file
print_info "Updated build.gradle content (first 20 lines):"
head -20 "$FOUND_PATH"

# Also fix any other device_apps versions
print_info "Checking for other device_apps versions..."
find "$HOME/.pub-cache/hosted" -path "*/device_apps-*/android/build.gradle" 2>/dev/null | while read -r other_file; do
    if [ "$other_file" != "$FOUND_PATH" ]; then
        print_info "Found another version at: $other_file"
        if ! grep -q "namespace " "$other_file"; then
            print_info "Fixing this version too..."
            $SUDO_CMD cp "$other_file" "${other_file}.backup.$(date +%Y%m%d_%H%M%S)"
            $SUDO_CMD sed -i '' "s/^group .*/&\n\nandroid {\n    namespace \"com.example.device_apps\"\n}/" "$other_file"
            print_success "Fixed: $other_file"
        fi
    fi
done

# Clean Gradle caches
print_info "Cleaning Gradle caches to apply changes..."
cd "$PROJECT_ROOT/android"
./gradlew clean 2>/dev/null || true

print_success "========================================"
print_success "✅ Fix completed successfully!"
print_success "========================================"
print_info "Next steps:"
echo "1. Run: flutter clean"
echo "2. Run: flutter pub get"
echo "3. Run: cd android && ./gradlew clean"
echo "4. Run: flutter run"

# Optional: Ask to run these commands
read -p "Do you want to run flutter clean and flutter pub get now? (y/n): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    print_info "Running flutter clean..."
    flutter clean
    
    print_info "Running flutter pub get..."
    flutter pub get
    
    print_info "Running gradle clean..."
    cd "$PROJECT_ROOT/android"
    ./gradlew clean
    
    print_success "Ready to run! Use 'flutter run' to start."
fi