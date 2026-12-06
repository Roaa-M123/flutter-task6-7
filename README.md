# flutter-task6-7
## Link
[https://drive.google.com/file/d/1kqwozlh8a8VISNRDqey9QJYYVt-Q48BS/view?usp=sharing]

## Screenshots

### Login Screen

<img width="622" height="933" alt="Screenshot 2026-11-30 003921" src="https://github.com/user-attachments/assets/3e3c682a-ea25-49dd-8593-b6e36395dcc8" />


### Home Screen
<img width="625" height="927" alt="Screenshot 2026-11-30 004137" src="https://github.com/user-attachments/assets/74826463-ca98-4a5d-91cf-85217fefba8a" />


### Favourites Screen

<img width="621" height="922" alt="Screenshot 2026-11-30 004220" src="https://github.com/user-attachments/assets/c8025406-73a0-4cc6-8979-a5ed2a8b780f" />


### search Screen
<img width="623" height="935" alt="Screenshot 2026-11-30 004157" src="https://github.com/user-attachments/assets/ec8b628e-3b33-4ece-bd01-036de00b608f" />

<img width="622" height="918" alt="Screenshot 2026-11-30 004247" src="https://github.com/user-attachments/assets/9e2f1ee3-8347-4bad-a37e-788100a8b8e8" />

--------------------------------------------
### 1. Why was the Home heart updated? What did the console show?

Using context.go() navigates to a new location in the GoRouter route configuration. When returning to Home, the previous Home page was recreated, so its initState() executed again and the favourites data was loaded again.

The console showed:

Home: initState

The message appeared again when Home was recreated.

### 2. Why was the Home heart still filled in Test 2? What did the console show?

Using context.push() places the Favourites page above Home in the navigation stack. The previous Home page remains mounted underneath it.

After removing an anime from Favourites and calling context.pop(), Home becomes visible again without being recreated or reloading its data.

The console did not show another Home: initState message.

### 3. Which screen had the correct favourites?

The Favourites screen displayed the correct updated data because the anime was removed there.

The Home screen displayed an old copy of the favourites state because it had not been updated.

### 4. How can Test 2 be fixed using what we have learned?

One solution is to return a result from the Favourites page using context.pop(true) when a favourite is changed.

The Home page can await the navigation result and reload its favourites when the returned value is true.

This solution works, but it requires passing results between pages and manually updating the affected screens.

### 5. Would this solution work well if 10 screens displayed favourites?

Not very well. Every screen would need to handle updates and reload its data separately.

This would make the application harder to maintain and increase code duplication. A centralized state-management solution would be more suitable for a larger application.

<img width="697" height="572" alt="Screenshot 2026-11-30 011139" src="https://github.com/user-attachments/assets/7a2c3a50-775d-4c4c-ac7e-ba04a9f87cac" />    <img width="711" height="562" alt="Screenshot 2026-11-30 011152" src="https://github.com/user-attachments/assets/6b9434f9-0cba-483d-9a26-7abe61ae4863" />

### 6.The release build

**What was missing?**

The `INTERNET` permission was missing from the main Android manifest file (`android/app/src/main/AndroidManifest.xml`).

The following permission was added:

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

**Why did the debug build work without it?**

The application worked in Debug mode because the INTERNET permission was available through the merged Android manifest, even though it was not explicitly declared in the main AndroidManifest.xml file.

However, the Release build did not have the required permission available, which prevented the application from making API requests.

Adding the INTERNET permission explicitly to the main AndroidManifest.xml ensured that it was included in the final Release APK.

**How was it fixed?**

I added the INTERNET permission to the main Android manifest file, rebuilt the application in Release mode, and installed it again. After adding the permission, the application was able to connect to the API successfully.

## before add permission although existing internet
<img width="557" height="1027" alt="Screenshot 2026-12-06 060607" src="https://github.com/user-attachments/assets/3045aeb9-586a-4c7f-bcae-eb71abfadf62" />

## after add permission in file (`android/app/src/main/AndroidManifest.xml`).

<img width="1543" height="393" alt="Screenshot 2026-12-06 062132" src="https://github.com/user-attachments/assets/d8a1022d-a7a4-4fd7-916c-bbf6cd7d2308" />

<img width="1112" height="295" alt="Screenshot 2026-12-06 060732" src="https://github.com/user-attachments/assets/6bcf9a34-440c-4e5c-8f54-d368c83fca70" />

<img width="597" height="942" alt="Screenshot 2026-12-06 060813" src="https://github.com/user-attachments/assets/858d9b30-1580-4dd0-a9cc-3d41d1495b2f" />

