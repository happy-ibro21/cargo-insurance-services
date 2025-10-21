# Cargo Insurance Services

Smart contract system that enables comprehensive cargo insurance management on the blockchain. Handles policy issuance with risk assessment, claim processing workflows, and subrogation procedures for cargo insurance providers.

The platform integrates policy creation with cargo valuation and coverage limits, automated claim filing with coverage validation, and approval workflows that track resolution timestamps. When claims require recovery from third parties, the subrogation module manages these cases separately while maintaining linkage to the original claim. This design pattern provides clear separation of concerns while ensuring data integrity across the insurance lifecycle. Each policy tracks its active status, claims validate against coverage amounts, and subrogation cases can only be initiated for approved claims.
