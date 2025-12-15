package vn.truonggiang.entity;

import java.math.BigDecimal;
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
@Table(name = "cart_item")
public class CartItemEntity {

    @Id
    @Column(name = "cartItemId", length = 36, nullable = false)
    private String cartItemId;

    @ToString.Exclude
    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "cartId", nullable = false)
    private CartEntity cart;

    @ToString.Exclude
    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "variantId", nullable = false)
    private ProductVariantEntity variant;

    @Column(name = "quantity", nullable = false)
    private Integer quantity = 1;

    @Column(name = "unitPrice", precision = 15, scale = 2, nullable = false)
    private BigDecimal unitPrice;

    /**
     * In data.sql this is a generated column (quantity * unitPrice).
     * Keep it read-only at JPA level.
     */
    @Column(name = "totalPrice", precision = 15, scale = 2, insertable = false, updatable = false)
    private BigDecimal totalPrice;

    @CreationTimestamp
    @Column(name = "createdAt", updatable = false)
    private Instant createdAt;

    @UpdateTimestamp
    @Column(name = "updatedAt")
    private Instant updatedAt;

    @PrePersist
    void prePersist() {
        if (this.cartItemId == null || this.cartItemId.isBlank()) {
            this.cartItemId = UUID.randomUUID().toString();
        }
    }
}
