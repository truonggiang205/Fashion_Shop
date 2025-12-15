package vn.truonggiang.entity;

import java.time.Instant;
import java.util.UUID;

import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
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
@Table(name = "image")
public class ProductImageEntity {

    @Id
    @Column(name = "imageId", length = 36, nullable = false)
    private String imageId;

    @ToString.Exclude
    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "productId", nullable = false)
    private ProductEntity product;

    @Column(name = "urlImage", length = 500, nullable = false)
    private String urlImage;

    @Column(name = "altText", length = 200)
    private String altText;

    @Column(name = "isMain", nullable = false)
    private boolean isMain = false;

    @CreationTimestamp
    @Column(name = "createdAt", updatable = false)
    private Instant createdAt;

    @UpdateTimestamp
    @Column(name = "updatedAt")
    private Instant updatedAt;

    @PrePersist
    void prePersist() {
        if (this.imageId == null || this.imageId.isBlank()) {
            this.imageId = UUID.randomUUID().toString();
        }
    }
}
