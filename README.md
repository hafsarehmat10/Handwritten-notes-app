# Handwritten Notes App (`Handwritten_notes_app`)

A complete, 18-screen Flutter + Dart mobile application matching the purple/indigo **Handwritten Notes** UI mockup with every screen, button, camera scanner, drawing canvas, folder manager, favorites, trash, themes, and auth flow fully working!

## Included Screens (All 18 Screens Working)
1. **Splash Screen**: Purple gradient backdrop with custom notebook + pen logo & animated loader.
2. **Onboarding Screen**: 4-slide interactive carousel ("Your Ideas Always With You") + Get Started button.
3. **Login Screen**: Email, Password (show/hide toggle), Forgot Password dialog, Sign In, Google/Apple login buttons, and Sign Up link.
4. **Signup Screen**: Full Name, Email, Password, Create Account, and Sign In link.
5. **Home Dashboard**: Personalized greeting ("Hello, Sarah!"), Search bar, Purple Promo Banner ("Keep your ideas organized! -> Create Note"), Quick Actions (`New Note`, `Scan`, `Folders`, `Settings`), and Pinned Notes.
6. **All Notes Screen**: Filter pills (`All`, `Text`, `Handwritten`, `Images`), live search, favorite star toggle, FAB, and 5-tab bottom navigation bar (`Home`, `Folders`, `+`, `Favorites`, `Trash`).
7. **Note Editor (Text)**: Rich text formatting bar (`B`, `I`, `U`, `Checklist`, `Bullet`, `More`), color dot selector, favorite star, and direct switch to Handwriting Canvas.
8. **Handwriting Editor**: Smooth Bezier drawing canvas with Pen, Highlighter, Shapes, Eraser, Undo/Redo, Stroke Thickness slider, and Color Swatches.
9. **Document Camera Scanner**: Real device camera integration (`image_picker`) + built-in Sample Document Capture fallback for emulators, crop frame overlay, `Retake`, and `Done` (saves scanned image directly into a note!).
10. **Folders Screen**: Search folders, color-coded folder cards (`Study`, `Work`, `Personal`, `Travel`) with live note counts, and `+ Create Folder` dialog.
11. **Folder Details Screen**: Folder header badge, filtered notes inside that folder, and `+ Add Note` button.
12. **Favorites Screen**: Dedicated view of all starred/favorited notes with instant un-favorite toggle.
13. **Trash Screen**: Deleted notes list with one-tap `Restore` per note and `Empty Trash` confirmation dialog.
14. **Settings Screen**: User profile header, `Dark Appearance` toggle, `Grid Layout` toggle, `Auto Save` toggle, `Theme Change` picker, `About`, `How to use`, and `Log out`.
15. **About Screen**: App version `1.0.0`, Quick Guide link, Privacy Policy dialog, and Contact Us dialog.
16. **Quick Guide Screen**: 5-step illustrated onboarding guide (`Create a new note`, `Write or draw`, `Use tools`, `Organize with folders`, `Mark important notes`) + `Got it`.
17. **Theme Change Screen**: Live theme switcher (`Light Theme`, `Dark Theme`, `Purple Theme`, `Blue Theme`) with instant app-wide color updates.
18. **Logout Modal**: Clean modal dialog ("Log out? You can continue as a guest next time.") with `Cancel` and red `Log out` action.

## How to Run in Android Studio
1. Extract `Handwritten_notes_app.zip`.
2. Open **Android Studio** -> **Open** -> select the `Handwritten_notes_app` folder.
3. Open the **Terminal** tab in Android Studio and run:
   ```bash
   flutter create .
   flutter pub get
   ```
   *(Note: If running on Android, `image_picker` works out-of-the-box for camera & gallery!)*
4. Connect your Android phone (USB Debugging ON) or start an Emulator, then click **Run (▶)**.
