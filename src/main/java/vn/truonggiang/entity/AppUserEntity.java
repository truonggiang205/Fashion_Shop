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
import jakarta.persistence.FetchType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.Lob;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.OneToMany;
import jakarta.persistence.OneToOne;
import jakarta.persistence.PrePersist;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import lombok.ToString;
import vn.truonggiang.enums.Gender;

@Getter
@Setter
@NoArgsConstructor
@Entity
@Table(name = "user")
public class AppUserEntity {

    @Id
    @Column(name = "userId", length = 36, nullable = false)
    private String userId;

    @Column(name = "fullName", length = 100, nullable = false)
    private String fullName;

    @Column(name = "email", length = 100, unique = true)
    private String email;

    @Column(name = "phone", length = 20)
    private String phone;

    @Enumerated(EnumType.STRING)
    @Column(name = "gender", length = 10)
    private Gender gender;

    @Column(name = "address", columnDefinition = "TEXT")
    private String address;

    @Column(name = "password", length = 255, nullable = false)
    private String password;

    @Lob
    @Column(name = "refreshToken")
    private String refreshToken;

    @Column(name = "isActive", nullable = false)
    private boolean isActive = true;

    @ToString.Exclude
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "roleId")
    private RoleEntity roleEntity;

    @CreationTimestamp
    @Column(name = "createdAt", updatable = false)
    private Instant createdAt;

    @UpdateTimestamp
    @Column(name = "updatedAt")
    private Instant updatedAt;

    @ToString.Exclude
    @OneToOne(mappedBy = "user")
    private CartEntity cart;

    @ToString.Exclude
    @OneToMany(mappedBy = "user")
    private Set<OrderEntity> orders = new LinkedHashSet<>();

    @ToString.Exclude
    @OneToMany(mappedBy = "user")
    private Set<ReviewEntity> reviews = new LinkedHashSet<>();

    @PrePersist
    void prePersist() {
        if (this.userId == null || this.userId.isBlank()) {
            this.userId = UUID.randomUUID().toString();
        }
    }
}
