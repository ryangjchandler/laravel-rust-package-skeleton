use laravel::foundation::ApplicationBuilder;
use laravel::testing::prelude::*;
use laravel_skeleton::SkeletonServiceProvider;

fn configure() -> ApplicationBuilder {
    Application::configure()
        .for_testing(env!("CARGO_MANIFEST_DIR"))
        .with_providers(|providers| {
            providers.add(SkeletonServiceProvider);
        })
}

fn create() -> Application {
    configure().create()
}

#[laravel::test(app = create)]
async fn the_package_route_returns_the_default_greeting(app: Application) {
    app.get("/skeleton")
        .await
        .assert_ok()
        .assert_see("Hello from laravel-skeleton!");
}

#[laravel::test]
async fn the_greeting_can_be_configured_with_an_environment_variable() {
    configure()
        .with_envs([("SKELETON_GREETING", "Howdy")])
        .create()
        .get("/skeleton")
        .await
        .assert_ok()
        .assert_see("Howdy");
}
