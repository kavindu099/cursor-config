# Git Commands Cheat Sheet

## Daily Workflow
```bash
# Check status
git status

# Add changes
git add .                    # All changes
git add file.js              # Specific file
git add *.tsx                # Pattern matching

# Commit
git commit -m "feat: add user authentication"
git commit -am "fix: resolve login bug"  # Add + commit

# Push
git push                     # Push current branch
git push origin main         # Push to specific branch
git push -u origin feature   # Set upstream and push

# Pull
git pull                     # Pull current branch
git pull origin main         # Pull specific branch
git pull --rebase            # Rebase instead of merge
```

## Branching
```bash
# Create branch
git branch feature-name
git checkout -b feature-name  # Create and switch

# Switch branch
git checkout main
git switch feature-name       # Modern syntax

# List branches
git branch                    # Local branches
git branch -a                 # All branches
git branch -r                 # Remote branches

# Delete branch
git branch -d feature-name    # Safe delete
git branch -D feature-name    # Force delete
git push origin --delete feature-name  # Delete remote
```

## Undoing Changes
```bash
# Unstage files
git reset HEAD file.js
git restore --staged file.js  # Modern syntax

# Discard changes
git checkout -- file.js
git restore file.js           # Modern syntax

# Amend last commit
git commit --amend -m "New message"
git commit --amend --no-edit  # Keep message

# Reset commits
git reset --soft HEAD~1       # Keep changes staged
git reset --hard HEAD~1       # Discard changes
git reset --hard origin/main  # Match remote
```

## Stashing
```bash
# Stash changes
git stash
git stash save "WIP: feature"

# List stashes
git stash list

# Apply stash
git stash pop                 # Apply and remove
git stash apply               # Apply and keep
git stash apply stash@{2}     # Apply specific stash

# Drop stash
git stash drop
git stash drop stash@{1}

# Clear all stashes
git stash clear
```

## Remote
```bash
# View remotes
git remote -v

# Add remote
git remote add origin <url>

# Change remote URL
git remote set-url origin <new-url>

# Fetch
git fetch                     # Fetch all
git fetch origin              # Fetch from origin

# Sync with remote
git fetch --prune             # Remove deleted branches
```

## Advanced
```bash
# Cherry-pick commit
git cherry-pick <commit-hash>

# Rebase
git rebase main               # Rebase on main
git rebase -i HEAD~3          # Interactive rebase last 3 commits

# Squash commits
git rebase -i HEAD~3          # Then mark commits as 'squash'

# View history
git log
git log --oneline
git log --graph --oneline --all

# Show changes
git diff                      # Working directory
git diff --staged             # Staged changes
git diff main..feature        # Compare branches

# Blame
git blame file.js             # Who changed what

# Clean
git clean -n                  # Dry run
git clean -fd                 # Remove untracked files and directories
```

## Conventional Commits
```bash
# Feature
git commit -m "feat: add user profile page"

# Bug fix
git commit -m "fix: resolve navigation bug"

# Documentation
git commit -m "docs: update API documentation"

# Refactor
git commit -m "refactor: improve authentication logic"

# Performance
git commit -m "perf: optimize image loading"

# Tests
git commit -m "test: add unit tests for auth service"

# Chore
git commit -m "chore: update dependencies"

# Style
git commit -m "style: format code with prettier"
```

## Common Workflows

### Feature Branch Workflow
```bash
# Start new feature
git checkout main
git pull
git checkout -b feature/user-auth

# Work on feature
git add .
git commit -m "feat: implement user login"

# Keep updated with main
git checkout main
git pull
git checkout feature/user-auth
git rebase main

# Push feature
git push -u origin feature/user-auth

# After PR is merged
git checkout main
git pull
git branch -d feature/user-auth
```

### Fix Production Bug
```bash
# Create hotfix branch
git checkout main
git pull
git checkout -b hotfix/critical-bug

# Fix and commit
git add .
git commit -m "fix: resolve critical authentication bug"

# Push hotfix
git push -u origin hotfix/critical-bug
```

### Sync Fork
```bash
# Add upstream
git remote add upstream <original-repo-url>

# Sync
git fetch upstream
git checkout main
git merge upstream/main
git push origin main
```