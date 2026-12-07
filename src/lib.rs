//! :package_description

use laravel::config::{Config, Env, Section};
use laravel::container::{Container, Registrar};
use laravel::foundation::ServiceProvider;
// <views>
use laravel::view::{View, data, view};
// </views>

// <migrations>
// Embeds every migration in `database/migrations`. `build.rs` makes Cargo
// rebuild when a migration is added or renamed.
laravel::db::migrations!(fn migrations = "database/migrations");

// </migrations>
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
            // <views>
            route.get("/skeleton/welcome", welcome);
            // </views>
        });
        // <views>

        // Render with `view("skeleton::welcome", ..)`. Applications can
        // override a view at `resources/views/vendor/skeleton/welcome.html`.
        app.views()
            .namespace("skeleton", laravel::embed!("resources/views"));
        // </views>
        // <assets>

        // Served at `/vendor/skeleton/<path>`; link them with
        // `vendor_asset("skeleton", "app.css")`.
        app.routing().assets("skeleton", laravel::embed!("public"));
        // </assets>
        // <migrations>

        // Runs alongside the application's migrations in filename order.
        app.migrations().add(migrations());
        // </migrations>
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
// <views>

/// `GET /skeleton/welcome`: the greeting rendered in a page.
pub async fn welcome(config: Section<SkeletonConfig>) -> View {
    view(
        "skeleton::welcome",
        data! { greeting => config.greeting.clone() },
    )
}
// </views>
