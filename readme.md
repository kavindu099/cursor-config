# Cursor Config 🎯

Personal Cursor IDE configuration, rules, commands, and templates for efficient development.

## 📁 Repository Structure

- **`rules/`** - Cursor AI rules for different tech stacks
- **`scripts/`** - Setup scripts for quick project initialization
- **`commands/`** - Useful commands and cheat sheets
- **`snippets/`** - Code snippets for faster development
- **`extensions/`** - Recommended Cursor extensions
- **`settings/`** - Cursor IDE settings and keybindings
- **`templates/`** - Project templates and boilerplates

## 🚀 Quick Start

### Next.js Project Setup
```bash
# Clone this repo
git clone https://github.com/yourusername/cursor-config.git ~/cursor-config

# In your Next.js project
~/cursor-config/scripts/setup-nextjs.sh
```

### Create Alias (Recommended)

Add to your `~/.zshrc` or `~/.bashrc`:
```bash
# Cursor setup aliases
alias cursor-nextjs="~/cursor-config/scripts/setup-nextjs.sh"
alias cursor-react="~/cursor-config/scripts/setup-react.sh"
alias cursor-commands="cat ~/cursor-config/commands/*.md | less"
```

Then reload:
```bash
source ~/.zshrc  # or source ~/.bashrc
```

## 📚 Available Rules

### Next.js
- **Base Rules** - Common Next.js best practices
- **Monolithic** - Full-stack Next.js with database
- **Separated** - Frontend with external backend

### React
- Component architecture
- State management
- Performance optimization

### TypeScript
- Type safety best practices
- Advanced TypeScript patterns

### Node.js
- API development
- Error handling
- Security practices

## 🛠️ Usage

### Setup Next.js Rules

**Separated Backend (Default for large apps):**
```bash
cd your-nextjs-project
~/cursor-config/scripts/setup-nextjs.sh
# Select: 1 (Separated)
```

**Monolithic (Full-stack Next.js):**
```bash
cd your-nextjs-project
~/cursor-config/scripts/setup-nextjs.sh
# Select: 2 (Monolithic)
```

### Manual Setup
```bash
# Separated backend
cat ~/cursor-config/rules/nextjs/base-rules.md \
    ~/cursor-config/rules/nextjs/separated-rules.md > .cursorrules

# Monolithic
cat ~/cursor-config/rules/nextjs/base-rules.md \
    ~/cursor-config/rules/nextjs/monolithic-rules.md > .cursorrules
```

## 📝 Commands Reference

Quick access to common commands:
```bash
# View all commands
cat ~/cursor-config/commands/*.md

# View specific commands
cat ~/cursor-config/commands/git-commands.md
cat ~/cursor-config/commands/docker-commands.md
```

## 🔧 Cursor Settings

Copy recommended Cursor settings:
```bash
# Copy settings
cp ~/cursor-config/settings/cursor-settings.json ~/.cursor/settings.json

# Copy keybindings
cp ~/cursor-config/settings/keybindings.json ~/.cursor/keybindings.json
```

## 🎨 Snippets

Install code snippets:
```bash
# Next.js snippets
cp ~/cursor-config/snippets/nextjs-snippets.json \
   ~/.cursor/snippets/

# React snippets
cp ~/cursor-config/snippets/react-snippets.json \
   ~/.cursor/snippets/
```

## 📦 Recommended Extensions

See `extensions/recommended-extensions.md` for a curated list of Cursor extensions.

## 🤝 Contributing

This is a personal configuration repository, but feel free to fork and customize for your own use!

## 📄 License

MIT License - Feel free to use and modify as needed.

## 🔗 Links

- [Cursor IDE](https://cursor.sh/)
- [Next.js Documentation](https://nextjs.org/docs)
- [React Documentation](https://react.dev/)

---

**Made with ❤️ for efficient development**