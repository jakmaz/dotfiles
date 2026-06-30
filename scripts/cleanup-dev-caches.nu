#!/usr/bin/env nu
# Dev Cache Cleanup Script

print "Starting storage cleanup..."

# 1. Homebrew
if not (which brew | is-empty) {
    print "🍺 Cleaning Homebrew cache..."
    ^brew cleanup -s
    let cache_dir = (^brew --cache | str trim)
    ^rm -rf $cache_dir
} else {
    ^rm -rf ~/Library/Caches/Homebrew
}

# 2. npm
if not (which npm | is-empty) {
    print "📦 Cleaning npm cache..."
    ^npm cache clean --force
} else {
    ^rm -rf ~/.npm/_cacache
}

# 3. Bun
# (bun pm cache rm requires a package.json, so we just rm the global directory)
print "🥟 Cleaning bun cache..."
^rm -rf ~/.bun/install/cache

# 4. Python pip
if not (which pip3 | is-empty) {
    print "🐍 Cleaning pip cache..."
    ^pip3 cache purge
} else if not (which pip | is-empty) {
    print "🐍 Cleaning pip cache..."
    ^pip cache purge
} else {
    ^rm -rf ~/Library/Caches/pip
}

# 5. Docker
if not (which docker | is-empty) {
    # Check if docker daemon is running
    try {
        ^docker info | ignore
        print "🐳 Cleaning Docker (dangling images, stopped containers, build caches)..."
        ^docker system prune -f
    } catch {
        print "🐳 Docker is not running. Skipping."
    }
} else {
    print "🐳 Docker is not installed. Skipping."
}

# 6. Java/Gradle Caches
print "☕️ Cleaning Gradle caches..."
^rm -rf ~/.gradle/caches/

print "\n✅ Cleanup complete!"
print "Run 'df -h /' to see your newly freed storage space."
