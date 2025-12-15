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
@Table(name = "order_item")
public class OrderItemEntity {

    @Id
    @Column(name = "orderItemId", length = 36, nullable = false)
    private String orderItemId;

    @ToString.Exclude
    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "orderId", nullable = false)
    private OrderEntity order;

    @ToString.Exclude
    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "variantId", nullable = false)
    private ProductVariantEntity variant;

    @Column(name = "quantity", nullable = false)
    private Integer quantity = 1;

    @Column(name = "unitPrice", precision = 15, scale = 2, nullable = false)
    private BigDecimal unitPrice;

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
        if (this.orderItemId == null || this.orderItemId.isBlank()) {
            this.orderItemId = UUID.randomUUID().toString();
        }
    }
}
