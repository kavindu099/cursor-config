# Cursor IDE Shortcuts & Commands

## AI Features
```
Cmd/Ctrl + K          Open AI inline edit
Cmd/Ctrl + L          Open AI chat sidebar
Cmd/Ctrl + I          Ask AI about selection
Cmd/Ctrl + Shift + L  Clear chat history
```

## Code Editing
```
Cmd/Ctrl + D          Select next occurrence
Cmd/Ctrl + Shift + L  Select all occurrences
Alt + Click           Add cursor
Alt + Cmd/Ctrl + Up/Down  Add cursor above/below

Cmd/Ctrl + /          Toggle comment
Cmd/Ctrl + Shift + /  Toggle block comment

Cmd/Ctrl + X          Cut line
Cmd/Ctrl + C          Copy line
Cmd/Ctrl + V          Paste

Cmd/Ctrl + Z          Undo
Cmd/Ctrl + Shift + Z  Redo

Cmd/Ctrl + ]          Indent
Cmd/Ctrl + [          Outdent

Alt + Up/Down         Move line up/down
Alt + Shift + Up/Down  Copy line up/down
```

## Navigation
```
Cmd/Ctrl + P          Quick open file
Cmd/Ctrl + Shift + P  Command palette
Cmd/Ctrl + Shift + O  Go to symbol in file
Cmd/Ctrl + T          Go to symbol in workspace

Cmd/Ctrl + G          Go to line
Cmd/Ctrl + Shift + \  Go to matching bracket

F12                   Go to definition
Alt + F12             Peek definition
Shift + F12           Find all references

Cmd/Ctrl + Click      Go to definition
```

## Search & Replace
```
Cmd/Ctrl + F          Find
Cmd/Ctrl + H          Replace
Cmd/Ctrl + Shift + F  Find in files
Cmd/Ctrl + Shift + H  Replace in files

F3 / Cmd/Ctrl + G     Find next
Shift + F3            Find previous
```

## Multi-Cursor & Selection
```
Alt + Click           Add cursor
Cmd/Ctrl + Alt + Up/Down  Add cursor above/below
Cmd/Ctrl + D          Add selection to next find match
Cmd/Ctrl + K Cmd/Ctrl + D  Skip current match

Cmd/Ctrl + L          Select line
Cmd/Ctrl + Shift + L  Select all occurrences
Cmd/Ctrl + U          Undo last cursor operation

Shift + Alt + Drag    Column (box) selection
Shift + Alt + I       Insert cursor at end of each line
```

## View & Layout
```
Cmd/Ctrl + B          Toggle sidebar
Cmd/Ctrl + J          Toggle panel
Cmd/Ctrl + `          Toggle terminal

Cmd/Ctrl + \          Split editor
Cmd/Ctrl + 1/2/3      Focus editor group

Cmd/Ctrl + +/-        Zoom in/out
Cmd/Ctrl + 0          Reset zoom

F11                   Toggle fullscreen
```

## File Management
```
Cmd/Ctrl + N          New file
Cmd/Ctrl + O          Open file
Cmd/Ctrl + S          Save file
Cmd/Ctrl + Shift + S  Save as
Cmd/Ctrl + K S        Save all

Cmd/Ctrl + W          Close editor
Cmd/Ctrl + K Cmd/Ctrl + W  Close all
```

## Terminal
```
Cmd/Ctrl + `          Toggle terminal
Cmd/Ctrl + Shift + `  New terminal
Cmd/Ctrl + Shift + C  Copy selection
Cmd/Ctrl + Shift + V  Paste
Cmd/Ctrl + Shift + K  Clear terminal
```

## AI Chat Tips
```
@workspace            Reference entire workspace
@file                 Reference current file
@code                 Reference selected code
@docs                 Search documentation

#file                 Include file in context
#symbol               Include symbol in context
```

## Cursor-Specific AI Commands
```
/edit                 Edit code with AI
/fix                  Fix errors in selection
/explain              Explain selected code
/optimize             Optimize performance
/comment              Add documentation comments
/test                 Generate tests
```

## Useful Command Palette Commands
```
> Reload Window
> Developer: Reload Window
> Clear Editor History
> Clear Chat History
> Format Document
> Organize Imports
> Transform to...
> Sort Lines Ascending
```

## Tips & Tricks

### Quick AI Edit
1. Select code
2. Press Cmd/Ctrl + K
3. Type instruction (e.g., "add error handling")
4. Press Enter

### AI Chat Context
- Use @workspace for codebase-wide questions
- Use @file for current file questions
- Include #file:path/to/file.ts for specific files
- Include #symbol:functionName for specific functions

### Multi-Cursor Editing
1. Alt + Click to add cursors
2. Type to edit all locations
3. Press Esc to return to single cursor

### Refactoring
1. Select code
2. Right-click → Refactor
3. Or use Cmd/Ctrl + Shift + R

### Snippets
Type snippet prefix + Tab
- `rfc` → React Function Component
- `useState` → useState hook
- `useEffect` → useEffect hook