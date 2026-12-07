//! :package_description

use laravel::config::{Config, Env, Section};
use laravel::container::{Container, Registrar};
use laravel::foundation::ServiceProvider;

/// The package's configuration, read from environment variables.
///
/// Applications can override any field in their `with_config` callback:
/// `config.section_mut::<SkeletonConfig>().greeting = "Hi!".into();`
#[derive(Debug, Clone, Section)]
pub struct SkeletonConfig {
    /// The text returned by the `GET /skeleton` route.
    #[env("SKELETON_GREETING", default = "Hello from laravel-skeleton!")]
    pub greeting: String,
}

/// Registers the package with a Laravel application.
///
/// ```ignore
/// Application::configure()
///     .with_providers(|providers| {
///         providers.add(laravel_skeleton::SkeletonServiceProvider);
///     })
/// ```
pub struct SkeletonServiceProvider;

impl ServiceProvider for SkeletonServiceProvider {
    fn config(&self, config: &mut Config, env: &Env) {
        // Load every `#[derive(Section)]` struct in this crate.
        config.discover(env!("CARGO_CRATE_NAME"), env);
    }

    fn register(&self, app: &mut Registrar) {
        // Register every `#[singleton]`, `#[bind]`, `#[command]`, listener,
        // and scheduled task in this crate.
        app.discover(env!("CARGO_CRATE_NAME"));

        app.routing().web(|route| {
            route.get("/skeleton", greeting);
        });
    }

    async fn boot(&self, _app: &Container) -> laravel::Result<()> {
        // Validate configuration or run startup checks...

        Ok(())
    }
}

/// `GET /skeleton`: the configured greeting.
pub async fn greeting(config: Section<SkeletonConfig>) -> String {
    config.greeting.clone()
}
