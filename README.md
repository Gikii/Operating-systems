# Linux Backup Scheduler

A robust Bash script designed for automated, scheduled directory backups and background process management. This tool operates natively on Linux/Unix systems, allowing users to configure recurring backup tasks, monitor active jobs, and safely terminate specific backup processes.

## Technologies and Tools

1. **Language:** Bash Scripting
2. **Environment:** Linux/Unix operating systems
3. **Core Utilities:** `cp`, `pgrep`, `kill`, `grep`, and standard POSIX text manipulation tools.

## Implemented Features

1. **Dual Execution Modes:** The script can be run in a user-friendly interactive mode (via a CLI menu) or a direct argument-based mode for integration into larger automation pipelines.
2. **Custom Scheduling:** Supports multiple backup frequencies triggered automatically in the background: every minute (`1m`), daily (`1d`), every two days (`2d`), and weekly (`7d`).
3. **Background Process Management:** Spawns backup tasks as background processes, effectively creating lightweight daemons using loop and sleep mechanics.
4. **Active Job Tracking:** Automatically stores metadata for every active backup job (including source paths, destination path, execution frequency, creation date, and process PID) in a dedicated local directory (`$HOME/kopie`).
5. **Job Termination:** Features an integrated process killer that reads the stored PIDs, allowing users to gracefully stop specific scheduled backup loops without affecting other system processes.
6. **Documentation:** Includes a fully formatted Linux manual page (`manual-kopiarka`) detailing the synopsis, options, and usage examples.

## Setup and Usage

To use the script, you must first make it executable on your Linux machine.

1. Clone the repository to your local machine.
2. Navigate to the directory containing the script.
3. Grant execution permissions:
   `chmod +x kopiarka.sh`

### Interactive Mode

To launch the script with the interactive menu, simply run it without any arguments:
`./kopiarka.sh`

Follow the on-screen prompts to create new backup jobs, or list and delete currently active ones.

### CLI Argument Mode

To immediately schedule a backup without user interaction, provide the source folder, destination folder, and the desired frequency as arguments:
`./kopiarka.sh [source_folder] [destination_folder] [backup_frequency]`

**Example:**
To back up `/home/user/source` to `/home/user/backup` every day:
`./kopiarka.sh /home/user/source /home/user/backup 1d`

## Installing the Manual Page

This project includes a standard Linux man page. To install and use it natively on your system:

1. Copy the manual file to your local man pages directory:
   `sudo cp manual-kopiarka /usr/local/share/man/man1/kopiarka.1`
2. Update the system's manual page database:
   `sudo mandb`
3. You can now access the documentation from anywhere in the terminal by typing:
   `man kopiarka`
