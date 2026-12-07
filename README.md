<!--delete-->
# Laravel Rust Package Skeleton

A minimal starting point for a [Laravel Rust](https://laravel.com/rust) package, following the [package development guide](https://laravel.com/rust/docs/packages).

1. Click **Use this template** on GitHub (or clone this repository) to create your package's repository.
2. Run `./configure.sh` and answer the prompts. It fills in your crate name, service provider name, environment variable prefix, author details, and description, then removes itself.
3. Run `cargo test`.

The skeleton contains a service provider, a configuration section read from environment variables, one route, and integration tests in `tests/package.rs`. Delete what you don't need and add views, assets, migrations, and commands as described in the guide.
<!--/delete-->
# laravel-skeleton

:package_description

## Installation

Add the crate to your Laravel Rust application:

```shell
cargo add laravel-skeleton
```

Then register the service provider in `src/app.rs`:

```rust
Application::configure()
    .with_providers(|providers| {
        providers.add(laravel_skeleton::SkeletonServiceProvider);
    })
```

## Configuration

| Variable | Default | Description |
| --- | --- | --- |
| `SKELETON_GREETING` | `Hello from laravel-skeleton!` | The text returned by `GET /skeleton`. |

You can also override the configuration in `src/app.rs`:

```rust
Application::configure()
    .with_config(|config, _| {
        config.section_mut::<laravel_skeleton::SkeletonConfig>().greeting = "Hi!".into();
    })
```

## Testing

```shell
cargo test
```

## License

The MIT License (MIT). See [LICENSE.md](LICENSE.md) for more information.
