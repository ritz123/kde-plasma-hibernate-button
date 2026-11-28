# Release Checklist

## Pre-Release

- [ ] Update `CHANGELOG.md` with new version and date
- [ ] Update version in `install.sh` (if needed)
- [ ] Test installation on fresh system
- [ ] Test uninstallation
- [ ] Verify all file paths are correct
- [ ] Check for typos in documentation

## Release

- [ ] Commit all changes
- [ ] Create git tag: `git tag -a v1.0.0 -m "Release v1.0.0"`
- [ ] Push to GitHub: `git push origin main --tags`
- [ ] Create GitHub Release with:
  - Release title: `v1.0.0`
  - Description: Summary + CHANGELOG note
  - Attach binary or provide installation instructions

## Post-Release

- [ ] Verify download link works
- [ ] Update any documentation references
- [ ] Close associated issues
- [ ] Announce release (if applicable)

---

## Installation Command

```bash
curl -sSL https://raw.githubusercontent.com/yourusername/kde-plasma-hibernate-button/main/install.sh | bash
```

Or:

```bash
git clone https://github.com/yourusername/kde-plasma-hibernate-button.git
cd kde-plasma-hibernate-button
chmod +x install.sh
./install.sh
```