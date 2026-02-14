# GitHub Release and Pub.dev Publishing Guide

This guide explains how to create GitHub releases and publish your package to pub.dev.

## Prerequisites

1. **GitHub Repository**: Your code should be pushed to GitHub
2. **pub.dev Account**: Create an account at https://pub.dev
3. **Verified Email**: Your pub.dev account must have a verified email
4. **All Changes Committed**: Make sure all your changes are committed and pushed

## Part 1: Creating a GitHub Release

### Step 1: Push Your Commits to GitHub

```bash
# Make sure you're on the main branch
git checkout main

# Push all commits to GitHub
git push origin main
```

### Step 2: Create a Git Tag

Create a tag for version 1.0.1:

```bash
# Create an annotated tag (recommended)
git tag -a v1.0.1 -m "Release version 1.0.1

- Added comprehensive dartdoc comments to public API
- Fixed type equality issue in InlineVariableRule
- Improved pub.dev documentation score to meet 20%+ threshold
- Resolved all 32 linter warnings"

# Push the tag to GitHub
git push origin v1.0.1
```

**Alternative: Lightweight tag (simpler but less informative)**
```bash
git tag v1.0.1
git push origin v1.0.1
```

### Step 3: Create Release on GitHub (Web Interface)

1. Go to your repository on GitHub: https://github.com/Rk-Thakur/dart_code_simplifier
2. Click on **"Releases"** (usually on the right sidebar, or go to `/releases`)
3. Click **"Create a new release"** or **"Draft a new release"**
4. Fill in the release details:
   - **Tag version**: Select `v1.0.1` (or type it if it doesn't exist)
   - **Release title**: `v1.0.1 - Documentation Improvements`
   - **Description**: Copy the content from your CHANGELOG.md for version 1.0.1:
     ```
     ## Documentation Improvements

     - Added comprehensive dartdoc comments to public API elements
     - Added library-level documentation to main export file
     - Added documentation to core classes: `SimplificationRule`, `DartCodeSimplifier`, `SimplifierVisitor`
     - Added documentation to utility classes: `SourceEdit`, `SimplificationMetrics`
     - Added documentation to rule classes: `BooleanReturnRule` and other rule implementations
     - Enabled `public_member_api_docs` lint rule to enforce documentation standards
     - Improved pub.dev documentation score to meet 20%+ threshold
     - Fixed type equality issue in `InlineVariableRule`
     ```
   - **Set as latest release**: Check this box
   - **Set as pre-release**: Leave unchecked (unless it's a beta/alpha)
5. Click **"Publish release"**

### Step 4: Verify Release

- Visit: https://github.com/Rk-Thakur/dart_code_simplifier/releases
- You should see your v1.0.1 release listed

## Part 2: Publishing to pub.dev

### Step 1: Verify Package Readiness

Before publishing, make sure:

1. **All tests pass**:
   ```bash
   dart test
   ```

2. **No linter errors**:
   ```bash
   dart analyze
   ```

3. **Documentation is complete**:
   ```bash
   dart doc
   ```

4. **pubspec.yaml is correct**:
   - Version number matches your release
   - All required fields are filled (name, description, homepage, repository)
   - Dependencies are properly specified

### Step 2: Dry Run (Test Publishing)

Always do a dry run first to catch any issues:

```bash
# This will validate your package without actually publishing
dart pub publish --dry-run
```

Fix any issues that come up.

### Step 3: Login to pub.dev

```bash
# This will open a browser for authentication
dart pub login
```

Or use a token:
```bash
dart pub login --token YOUR_TOKEN
```

### Step 4: Publish to pub.dev

```bash
# Publish the package
dart pub publish
```

**Important Notes:**
- Publishing is **permanent** - you cannot delete or unpublish packages
- You can publish new versions, but old versions remain
- Make sure you're ready before running this command!

### Step 5: Verify Publication

1. Visit: https://pub.dev/packages/dart_code_simplifier
2. Your package should appear (may take a few minutes)
3. Check that all information is correct

## Quick Reference Commands

### For GitHub Release:
```bash
# Tag and push
git tag -a v1.0.1 -m "Release version 1.0.1"
git push origin v1.0.1

# Then create release on GitHub web interface
```

### For pub.dev Publishing:
```bash
# Test first
dart pub publish --dry-run

# Login
dart pub login

# Publish
dart pub publish
```

## Version Numbering

Follow semantic versioning (semver):
- **MAJOR.MINOR.PATCH** (e.g., 1.0.1)
- **MAJOR**: Breaking changes
- **MINOR**: New features (backward compatible)
- **PATCH**: Bug fixes, documentation (backward compatible)

## Updating for Future Releases

1. Update version in `pubspec.yaml`
2. Update `CHANGELOG.md` with new changes
3. Commit changes
4. Create new tag
5. Create GitHub release
6. Publish to pub.dev

## Troubleshooting

### Common Issues:

1. **"Package already exists"**: Version number already published - increment version
2. **"Invalid package name"**: Check pubspec.yaml name (lowercase, underscores only)
3. **"Missing required fields"**: Ensure homepage, repository, issue_tracker are set
4. **"Documentation score too low"**: Add more dartdoc comments
5. **"Tests failing"**: Fix failing tests before publishing

## Additional Resources

- [pub.dev Publishing Guide](https://dart.dev/tools/pub/publishing)
- [GitHub Releases Documentation](https://docs.github.com/en/repositories/releasing-projects-on-github/managing-releases-in-a-repository)
- [Semantic Versioning](https://semver.org/)

