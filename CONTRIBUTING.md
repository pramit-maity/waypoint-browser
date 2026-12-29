# Contributing to Waypoint Browser

The [component map](README.md#components) links to the twelve source folders and their repositories. Use the component repository for isolated changes. Send integration, packaging and cross-component changes here. One pull request is enough. Link related issues so maintainers can synchronize the other copy.

## First issue or pull request

Pick a public test page that renders incorrectly. Reduce it to a short local fixture and describe the smallest change that reproduces the difference.

1. Check for an existing issue. Include the operating system, build or commit, steps to reproduce, expected result and actual result. Use synthetic data and remove personal details from logs.
2. Fork the repository and create a branch from `main`. Keep the change focused. If behavior changes, add a small regression test with the fix.
3. Run the relevant tests. List the commands, results and any checks you could not run. For rendering changes include a before-and-after capture at the same viewport, scale and font settings.
4. Open a pull request with the reason for the change. Keep upstream notices intact and identify the source and license of any new dependency or asset.

## Testing

From the root of a [full Waypoint checkout](https://github.com/pramit-maity/waypoint-browser/blob/main/BUILD.md#source-build) in Windows Developer PowerShell, run the following command.

```powershell
.\Build.ps1 -AppOnly
```

For a desktop integration check, follow the [browser build guide](https://github.com/pramit-maity/waypoint-browser/blob/main/BUILD.md). Use a temporary profile and test pages without personal data. Avoid posting credentials, private URLs or security-sensitive reproduction details in public issues.

## Rights and attribution

By submitting an original contribution for inclusion, you agree to the [Waypoint Community License](LICENSE). This permits free sharing with credit and restricts resale. Contributions to separately licensed files follow their own terms. The [Storage component](components/browser-storage/LICENSE) uses the MIT license. Submit only work you have permission to contribute. Keep original credits and mark any changes to upstream files. You retain rights in your own contribution.
