package vn.truonggiang.entity;

import java.time.Instant;
import java.util.LinkedHashSet;
import java.util.Set;
import java.util.UUID;

import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.OneToMany;
import jakarta.persistence.PrePersist;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import lombok.ToString;

@Getter
@Setter
@NoArgsConstructor
@Entity
@Table(name = "role")
public class RoleEntity {

    @Id
    @Column(name = "roleId", length = 36, nullable = false)
    private String roleId;

    @Column(name = "roleName", length = 50, nullable = false, unique = true)
    private String roleName;

    @Column(name = "description", columnDefinition = "TEXT")
    private String description;

    @Column(name = "isActive", nullable = false)
    private boolean isActive = true;

    @CreationTimestamp
    @Column(name = "createdAt", updatable = false)
    private Instant createdAt;

    @UpdateTimestamp
    @Column(name = "updatedAt")
    private Instant updatedAt;

    @ToString.Exclude
    @OneToMany(mappedBy = "roleEntity")
    private Set<AppUserEntity> users = new LinkedHashSet<>();

    @ToString.Exclude
    @OneToMany(mappedBy = "role")
    private Set<RolePermissionEntity> rolePermissions = new LinkedHashSet<>();

    @PrePersist
    void prePersist() {
        if (this.roleId == null || this.roleId.isBlank()) {
            this.roleId = UUID.randomUUID().toString();
        }
    }
}
