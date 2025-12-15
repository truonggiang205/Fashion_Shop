package vn.truonggiang.entity;

import java.time.Instant;
import java.util.LinkedHashSet;
import java.util.Set;
import java.util.UUID;

import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.Lob;
import jakarta.persistence.ManyToOne;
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
@Table(name = "category")
public class CategoryEntity {

    @Id
    @Column(name = "categoryId", length = 36, nullable = false)
    private String categoryId;

    @Column(name = "categoryName", length = 100, nullable = false, unique = true)
    private String categoryName;

    @ToString.Exclude
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "parentCategoryId")
    private CategoryEntity parentCategory;

    @ToString.Exclude
    @OneToMany(mappedBy = "parentCategory")
    private Set<CategoryEntity> children = new LinkedHashSet<>();

    @Column(name = "slug", length = 150, nullable = false, unique = true)
    private String slug;

    /**
     * Stored as JSON in MySQL (data.sql). Keep as String for portability.
     */
    @Lob
    @Column(name = "images")
    private String images;

    @Column(name = "isActive", nullable = false)
    private boolean isActive = true;

    @CreationTimestamp
    @Column(name = "createdAt", updatable = false)
    private Instant createdAt;

    @UpdateTimestamp
    @Column(name = "updatedAt")
    private Instant updatedAt;

    @ToString.Exclude
    @OneToMany(mappedBy = "category")
    private Set<ProductEntity> products = new LinkedHashSet<>();

    @PrePersist
    void prePersist() {
        if (this.categoryId == null || this.categoryId.isBlank()) {
            this.categoryId = UUID.randomUUID().toString();
        }
    }
}
