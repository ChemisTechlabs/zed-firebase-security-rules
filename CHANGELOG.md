# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.2.0] - 2026-12-06

### Added

- CI workflows and justfile with a `just all` local gate (manifest validation, query schema lint, formatting check, fixture parsing)
- Release and Zed extensions registry publish workflows gated on CI passing
- CONTRIBUTING.md and project policies (AGENTS.md, AI_POLICY.md)
- Advanced Firestore rules test fixture (`test/firestore-advanced.rules`)

### Changed

- Synced syntax highlighting query schemas from tree-sitter-firebase-security-rules
- Bumped the pinned grammar commit to d29fcd34c9a893bde2be642e46cda94e510933f8
- Updated `.rules` test fixtures for the current grammar
- Updated README with the current project status
- Migrated license back to BSD-3-Clause

## [0.1.1] - 2025-10-08

### Added

- Created a CHANGELOG.md

### Changed

- Migrated license to MIT to comply with Zed extension requirements

## [0.1.0] - 2025-05-13

### Added

- Updated syntax highlighting schemas to support new grammar features
- Upgraded tree-sitter parser for improved performance

### Changed

- Enhanced README documentation
- Updated license to BSD-3-Clause
- Improved extension description

## [0.0.1] - 2024-10-11

### Added

- Initial Firebase Security Rules language support for Zed
- Syntax highlighting schemas with semantic token support
- Tree-sitter grammar integration
- Special highlighting for database paths
- Test files for validation

### Fixed

- Corrected grammar repository references
- Fixed typos in documentation
