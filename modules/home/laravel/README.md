# Laravel

`hm.nix` installs PHP 8.3 with the extensions Laravel projects need (bcmath,
gd, intl, the MySQL and PostgreSQL drivers, redis, …), Composer, and the
`mariadb`, PostgreSQL and Redis clients, plus the `php artisan` and
`composer` aliases (`pa`, `pam`, `ci`, …). Every computer gets it through
`../shared.nix`; `default.nix` wraps it for hosts that use
`home-manager.users.<name>`.

Packages only: no database server runs. On the Macs, `enableLaravel` adds
Homebrew servers and their launchd agents (`../services`); it is off.

The PostgreSQL client is `postgresql_17`, the major version of the Homebrew
`postgresql@17` the Macs run (Homebrew comes first on their `PATH`). It was
nixpkgs' default `postgresql` (18) until 2026-12-11, when the Linux
computers started importing this module too; there a second, different
PostgreSQL in the same home profile would collide.

The Linux app set (`../../nixos/mac-apps.nix`) used to install a plain
`php83` and `postgresql_17` of its own. Both were dropped for these: a plain
`php83` would collide with this PHP in the home profile.
