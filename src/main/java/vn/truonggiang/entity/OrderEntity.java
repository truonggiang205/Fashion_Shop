package vn.truonggiang.entity;

import java.math.BigDecimal;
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
import jakarta.persistence.OneToOne;
import jakarta.persistence.PrePersist;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import lombok.ToString;
import vn.truonggiang.enums.OrderStatus;
import vn.truonggiang.enums.PaymentMethod;

@Getter
@Setter
@NoArgsConstructor
@Entity
@Table(name = "order")
public class OrderEntity {

    @Id
    @Column(name = "orderId", length = 36, nullable = false)
    private String orderId;

    @ToString.Exclude
    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "userId", nullable = false)
    private AppUserEntity user;

    @Column(name = "totalAmount", precision = 15, scale = 2, nullable = false)
    private BigDecimal totalAmount;

    @Enumerated(EnumType.STRING)
    @Column(name = "paymentMethod", length = 30, nullable = false)
    private PaymentMethod paymentMethod;

    @Enumerated(EnumType.STRING)
    @Column(name = "orderStatus", length = 30)
    private OrderStatus orderStatus = OrderStatus.Pending;

    @CreationTimestamp
    @Column(name = "createdAt", updatable = false)
    private Instant createdAt;

    @UpdateTimestamp
    @Column(name = "updatedAt")
    private Instant updatedAt;

    @ToString.Exclude
    @OneToMany(mappedBy = "order")
    private Set<OrderItemEntity> items = new LinkedHashSet<>();

    @ToString.Exclude
    @OneToOne(mappedBy = "order")
    private PaymentEntity payment;

    @PrePersist
    void prePersist() {
        if (this.orderId == null || this.orderId.isBlank()) {
            this.orderId = UUID.randomUUID().toString();
        }
    }
}
