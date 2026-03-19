# Primary Monitor Switcher for OBS

A lightweight Lua script for **OBS Studio** that automatically toggles the visibility of specific sources based on which monitor is currently set as the **Primary Display** in Windows.

## 🚀 Features

* **Automatic Detection:** Detects Windows Primary Monitor changes in real-time.
* **Instant Logic Toggle:** Use the "Invert Monitor Logic" option to swap sources immediately without changing system settings.
* **Global Scene Support:** Automatically updates source visibility across all scenes in your OBS collection.
* **Performance Optimized:** Uses Windows FFI (Foreign Function Interface) for low-level API calls with minimal CPU overhead.
* **Clean UI:** Simple dropdown menus to select your sources directly within OBS.

## 🛠 Installation

1.  **Download** the `primary_monitor_switcher.lua` file from this repository.
2.  Open **OBS Studio**.
3.  Go to the top menu: **Tools** ➔ **Scripts**.
4.  Click the **[+]** (plus) icon in the "Loaded Scripts" tab.
5.  Select the `primary_monitor_switcher.lua` file you downloaded.

## ⚙️ Configuration

Once loaded, configure the following settings in the script's properties window:

* **Enable Script:** Toggle the automation on or off.
* **Invert Monitor Logic:** Instantly swaps the assignment of Source 1 and Source 2 (useful if your monitors are detected in reverse order).
* **Monitor 1 Source:** Select the source to show when Display 1 is the Primary monitor.
* **Monitor 2 Source:** Select the source to show when Display 2 is the Primary monitor.
