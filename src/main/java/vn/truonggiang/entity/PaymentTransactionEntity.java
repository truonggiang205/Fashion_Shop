package vn.truonggiang.entity;

import java.time.Instant;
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
import jakarta.persistence.PrePersist;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import lombok.ToString;
import vn.truonggiang.enums.PaymentGateway;

@Getter
@Setter
@NoArgsConstructor
@Entity
@Table(name = "payment_transaction")
public class PaymentTransactionEntity {

    @Id
    @Column(name = "transactionId", length = 36, nullable = false)
    private String transactionId;

    @ToString.Exclude
    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "paymentId", nullable = false)
    private PaymentEntity payment;

    @Enumerated(EnumType.STRING)
    @Column(name = "gateway", length = 20, nullable = false)
    private PaymentGateway gateway;

    @Column(name = "txnRef", length = 100, nullable = false)
    private String txnRef;

    @Column(name = "gatewayTxnId", length = 100)
    private String gatewayTxnId;

    @Column(name = "responseMessage", columnDefinition = "TEXT")
    private String responseMessage;

    @Column(name = "secureHash", length = 255)
    private String secureHash;

    @CreationTimestamp
    @Column(name = "createdAt", updatable = false)
    private Instant createdAt;

    @UpdateTimestamp
    @Column(name = "updatedAt")
    private Instant updatedAt;

    @PrePersist
    void prePersist() {
        if (this.transactionId == null || this.transactionId.isBlank()) {
            this.transactionId = UUID.randomUUID().toString();
        }
    }
}
