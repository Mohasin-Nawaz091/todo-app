# Todo App - Flutter

A professional and feature-rich todo application built with Flutter, featuring beautiful animations, comprehensive task management, and a modern UI.

## ✨ Features

### Core Features
- ✅ **Add new todos** - Quick and easy task creation
- ✅ **Edit todos** - Modify existing tasks with full details
- ✅ **Mark todos as complete/incomplete** - Toggle completion status
- ✅ **Delete todos** - Swipe to delete with smooth animations
- ✅ **Search functionality** - Search through todos, categories, and notes
- ✅ **Filter todos** - View All, Active, Completed, or Overdue tasks
- ✅ **Clear completed todos** - Bulk delete completed tasks

### Advanced Features
- 🎨 **Splash Screen** - Beautiful animated splash screen on app launch
- 📅 **Due Dates** - Set due dates and times for tasks
- ⚡ **Priority Levels** - Assign priority (None, Low, Medium, High) to tasks
- 🏷️ **Categories** - Organize tasks with custom categories
- 📝 **Notes** - Add detailed notes to each task
- ⏰ **Overdue Detection** - Automatic detection and highlighting of overdue tasks
- 🌙 **Dark Mode** - Toggle between light and dark themes
- 💾 **Local Storage** - Persistent storage using SharedPreferences
- 🎭 **Smooth Animations** - Professional animations throughout the app
- 📱 **Responsive Design** - Works beautifully on all screen sizes

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (3.0.0 or higher)
- Dart SDK
- Android Studio / VS Code with Flutter extensions

### Installation

1. Install dependencies:
```bash
flutter pub get
```

2. Run the app:
```bash
flutter run
```

## 📁 Project Structure

```
lib/
  └── main.dart          # Main application file with all widgets and logic
```

## 📦 Dependencies

- `flutter`: Flutter SDK
- `shared_preferences: ^2.2.2`: For local storage persistence
- `intl: ^0.19.0`: For date and time formatting
- `flutter_slidable: ^3.0.1`: For swipe-to-delete functionality

## 🎯 Usage Guide

### Adding a Todo
1. Enter a todo item in the text field at the top
2. Tap the "+" button or press Enter
3. In the dialog, you can optionally:
   - Add a category
   - Add notes
   - Set a due date and time
   - Assign a priority level

### Managing Todos
- **Complete/Uncomplete**: Tap the checkbox next to a todo
- **Edit**: Swipe left on a todo and tap "Edit"
- **Delete**: Swipe left on a todo and tap "Delete"
- **Search**: Tap the search icon to search through todos
- **Filter**: Use the filter chips (All, Active, Completed, Overdue)

### Settings
- Tap the settings icon in the top right
- Toggle Dark Mode on/off

### Visual Indicators
- **Red border**: Overdue tasks (not completed)
- **Priority dot**: Color-coded priority indicator
- **Category chip**: Shows the task category
- **Due date**: Displays date and time with overdue warning

## 🎨 Design Features

- **Gradient Backgrounds**: Beautiful purple gradient theme
- **Material Design 3**: Modern Material Design components
- **Smooth Animations**: Fade, scale, and slide animations
- **Professional UI**: Clean, modern interface
- **Dark Mode Support**: Full dark theme support

## 💾 Data Persistence

All todos are automatically saved to local storage using SharedPreferences. Your data persists between app sessions, including:
- Todo text, completion status, due dates
- Priority levels, categories, and notes
- Theme preferences (dark/light mode)

## 🔧 Technical Details

- **State Management**: Flutter StatefulWidget
- **Local Storage**: SharedPreferences for persistence
- **Animations**: Flutter AnimationController and Tween animations
- **Date/Time**: intl package for formatting
- **Swipe Actions**: flutter_slidable package

## 📱 Platform Support

- ✅ Android
- ✅ iOS
- ✅ Web
- ✅ Desktop (Windows, macOS, Linux)

---

Built with ❤️ using Flutter
