module uim.foundation.emf;
public import uim.foundation.emf.attributes : Entity, Required, Label, Description, ReadOnly, ModelIgnore, Identity, FieldName;
public import uim.foundation.emf.metadata : FieldKind, EntityField, EntityMetadata, describeEntity;
public import uim.foundation.emf.registry : ModelRegistry;

public import uim.foundation.emf.constraints : EntityMinLength, EntityMaxLength, EntityMinimum, EntityMaximum, EntityNonNegative;
public import uim.foundation.emf.validation : validateEntity, validateUpdate, validateWith, EntityValidator;

public import uim.foundation.emf.relationships : RelationshipKind, RelationshipMetadata, OneToOne, OneToMany, ManyToOne, ManyToMany, Composition;

public import uim.foundation.emf.changes : EntityState, FieldChange, ChangeSet, ChangeTracker, snapshotEntity;

public import uim.foundation.emf.constraints : ConstraintMetadata;
public import uim.foundation.emf.exporting : exportEntity, exportModelRegistry, serializeModelCatalog;

public import uim.foundation.emf.evolution : modelFingerprint, compareModels, ModelChangeKind, ModelChange, ModelDifference;

public import uim.foundation.emf.compatibility : CompatibilityLevel, CompatibilityFinding, CompatibilityReport, analyzeCompatibility;
