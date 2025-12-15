package vn.truonggiang.entity;

import java.time.Instant;
import java.util.LinkedHashSet;
import java.util.Set;
import java.util.UUID;

import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Id;
import jakarta.persistence.OneToMany;
import jakarta.persistence.PrePersist;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import lombok.ToString;
import vn.truonggiang.enums.HttpVerb;

@Getter
@Setter
@NoArgsConstructor
@Entity
@Table(name = "permission")
public class PermissionEntity {

    @Id
    @Column(name = "permissionId", length = 36, nullable = false)
    private String permissionId;

    @Column(name = "permissionName", length = 100, nullable = false, unique = true)
    private String permissionName;

    @Column(name = "description", columnDefinition = "TEXT")
    private String description;

    @Column(name = "isActive", nullable = false)
    private boolean isActive = true;

    @Column(name = "apiPath", length = 255)
    private String apiPath;

    @Enumerated(EnumType.STRING)
    @Column(name = "method", nullable = false, length = 10)
    private HttpVerb method;

    @Column(name = "module", length = 50)
    private String module;

    @CreationTimestamp
    @Column(name = "createdAt", updatable = false)
    private Instant createdAt;

    @UpdateTimestamp
    @Column(name = "updatedAt")
    private Instant updatedAt;

    @ToString.Exclude
    @OneToMany(mappedBy = "permission")
    private Set<RolePermissionEntity> rolePermissions = new LinkedHashSet<>();

    @PrePersist
    void prePersist() {
        if (this.permissionId == null || this.permissionId.isBlank()) {
            this.permissionId = UUID.randomUUID().toString();
        }
    }
}
