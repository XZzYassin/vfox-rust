# vfox-rust

rust plugin for [vfox](https://vfox.dev/) .

`vfox search rust` now syncs the official Rust stable release history at runtime and falls back to a built-in snapshot if the upstream source is unavailable.

After installation, the plugin also links the current toolchain's standard library into the `rustc` layout so newly installed Rust versions can compile programs immediately.

## Install
After installing [vfox](https://vfox.dev/), install the plugin by running:
```vfox add rust```
