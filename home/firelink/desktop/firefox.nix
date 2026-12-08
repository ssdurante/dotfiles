{ ... }:

{
  programs.firefox = {
    enable = true;

    # The profile Firefox created on first run, kept so logins, history and
    # containers stay.
    profiles.default = {
      id = 0;
      path = "gusvrz0m.default";
      isDefault = true;
    };

    # Extensions come from AMO through enterprise policy, so Firefox installs
    # and updates them itself.
    policies.ExtensionSettings = {
      # Multi-Account Containers
      "@testpilot-containers" = {
        installation_mode = "normal_installed";
        install_url = "https://addons.mozilla.org/firefox/downloads/latest/multi-account-containers/latest.xpi";
      };
      # 1Password
      "{d634138d-c276-4fc8-924b-40a0ea21d284}" = {
        installation_mode = "normal_installed";
        install_url = "https://addons.mozilla.org/firefox/downloads/latest/1password-x-password-manager/latest.xpi";
      };
    };
  };
}
