// Remove the systemd service file from the generated project when the user
// opted out of the systemd template.
if !variable::get("include_systemd") {
    let name = variable::get("crate_name");
    let f = `${name}.service`;
    if file::exists(f) {
        file::delete(f);
    }
}
