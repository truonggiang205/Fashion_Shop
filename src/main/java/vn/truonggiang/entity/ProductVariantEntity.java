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
import jakarta.persistence.ManyToOne;
import jakarta.persistence.OneToMany;
import jakarta.persistence.PrePersist;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import lombok.ToString;
import vn.truonggiang.enums.ProductSize;

@Getter
@Setter
@NoArgsConstructor
@Entity
@Table(name = "product_variant")
public class ProductVariantEntity {

    @Id
    @Column(name = "variantId", length = 36, nullable = false)
    private String variantId;

    @ToString.Exclude
    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "productId", nullable = false)
    private ProductEntity product;

    @Enumerated(EnumType.STRING)
    @Column(name = "size", length = 10)
    private ProductSize size;

    @Column(name = "color", length = 50)
    private String color;

    @Column(name = "stock")
    private Integer stock = 0;

    @Column(name = "skuVariant", length = 50, nullable = false, unique = true)
    private String skuVariant;

    @CreationTimestamp
    @Column(name = "createdAt", updatable = false)
    private Instant createdAt;

    @UpdateTimestamp
    @Column(name = "updatedAt")
    private Instant updatedAt;

    @ToString.Exclude
    @OneToMany(mappedBy = "variant")
    private Set<CartItemEntity> cartItems = new LinkedHashSet<>();

    @ToString.Exclude
    @OneToMany(mappedBy = "variant")
    private Set<OrderItemEntity> orderItems = new LinkedHashSet<>();

    @PrePersist
    void prePersist() {
        if (this.variantId == null || this.variantId.isBlank()) {
            this.variantId = UUID.randomUUID().toString();
        }
    }
}
