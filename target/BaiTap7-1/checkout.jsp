<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Checkout | Music Store</title>
    <link rel="stylesheet" href="styles/main.css" type="text/css"/>
</head>
<body>

<div class="header">
    <div class="container">
        <div class="brand">Music Store</div>
        <nav class="nav">
            <a href="index.jsp" class="btn btn-ghost btn-sm">Trang chủ</a>
            <a href="cart?action=view" class="btn btn-ghost btn-sm">Giỏ hàng</a>
        </nav>
    </div>
</div>

<section class="container hero">
    <h1>Thanh toán</h1>
    <p class="muted">Vui lòng kiểm tra đơn hàng và điền thông tin cần thiết để hoàn tất.</p>
</section>

<div class="container grid grid-2">

    <!-- TÓM TẮT ĐƠN HÀNG -->
    <section class="card">
        <h2>Đơn hàng của bạn</h2>

        <c:choose>
            <c:when test="${empty sessionScope.cart or empty sessionScope.cart.items}">
                <div class="alert alert--warning">Giỏ hàng đang trống.</div>
                <p class="mt-3">
                    <a class="btn btn-primary" href="cart?action=shop">Tiếp tục mua sắm</a>
                </p>
            </c:when>
            <c:otherwise>
                <table>
                    <thead>
                    <tr>
                        <th>Sản phẩm</th>
                        <th class="right">SL</th>
                        <th class="right">Đơn giá</th>
                        <th class="right">Thành tiền</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:set var="grandTotal" value="0"/>
                    <c:forEach var="item" items="${sessionScope.cart.items}">
                        <%-- cố gắng lấy item.total; nếu không có thì nhân price*quantity --%>
                        <c:set var="lineTotal"
                               value="${empty item.total ? (item.product.price * item.quantity) : item.total}"/>
                        <tr>
                            <td>
                                <strong><c:out value="${item.product.description}"/></strong>
                                <div class="muted">Mã: <span class="badge"><c:out value="${item.product.code}"/></span></div>
                            </td>
                            <td class="right"><c:out value="${item.quantity}"/></td>
                            <td class="right"><fmt:formatNumber value="${item.product.price}"
                                                                type="currency" currencySymbol="$"
                                                                minFractionDigits="2" maxFractionDigits="2"/></td>
                            <td class="right"><fmt:formatNumber value="${lineTotal}"
                                                                type="currency" currencySymbol="$"
                                                                minFractionDigits="2" maxFractionDigits="2"/></td>
                        </tr>
                        <c:set var="grandTotal" value="${grandTotal + lineTotal}"/>
                    </c:forEach>
                    </tbody>
                    <tfoot>
                    <tr>
                        <th colspan="3" class="right">Tạm tính</th>
                        <th class="right"><fmt:formatNumber value="${grandTotal}"
                                                            type="currency" currencySymbol="$"
                                                            minFractionDigits="2" maxFractionDigits="2"/></th>
                    </tr>
                    <tr>
                        <th colspan="3" class="right">Phí vận chuyển</th>
                        <th class="right">Miễn phí</th>
                    </tr>
                    <tr>
                        <th colspan="3" class="right">Tổng thanh toán</th>
                        <th class="right"><fmt:formatNumber value="${grandTotal}"
                                                            type="currency" currencySymbol="$"
                                                            minFractionDigits="2" maxFractionDigits="2"/></th>
                    </tr>
                    </tfoot>
                </table>
            </c:otherwise>
        </c:choose>
    </section>

    <!-- FORM THANH TOÁN -->
    <section class="card">
        <h2>Thông tin thanh toán</h2>

        <%-- Hiển thị lỗi tổng quát (nếu servlet đặt vào requestScope.error) --%>
        <c:if test="${not empty requestScope.error}">
            <div class="alert alert--danger">${requestScope.error}</div>
        </c:if>

        <form action="checkout" method="post">
            <input type="hidden" name="action" value="placeOrder"/>

            <fieldset>
                <legend class="muted">Khách hàng & giao hàng</legend>

                <label for="fullName">Họ và tên</label>
                <input id="fullName" name="fullName" type="text"
                       value="${param.fullName}" maxlength="80" placeholder="Nguyễn Ngân Trường" required/>

                <label for="email">Email</label>
                <input id="email" name="email" type="email"
                       value="${param.email}" required placeholder="you@example.com"/>

                <label for="phone">Số điện thoại</label>
                <input id="phone" name="phone" type="text"
                       value="${param.phone}" required pattern="^[0-9+\-\s]{8,20}$" placeholder="09xxxxxxxx"/>

                <label for="address">Địa chỉ</label>
                <input id="address" name="address" type="text"
                       value="${param.address}" required placeholder="Số nhà, đường, phường/xã"/>

                <div class="grid grid-2">
                    <div>
                        <label for="city">Tỉnh/Thành</label>
                        <input id="city" name="city" type="text" value="${param.city}" required/>
                    </div>
                    <div>
                        <label for="postal">Mã bưu chính</label>
                        <input id="postal" name="postal" type="text" value="${param.postal}" required/>
                    </div>
                </div>
            </fieldset>

            <fieldset class="mt-3">
                <legend class="muted">Phương thức thanh toán</legend>

                <label for="method">Chọn phương thức</label>
                <select id="method" name="method" required>
                    <option value="">-- Chọn --</option>
                    <option value="CARD" ${param.method == 'CARD' ? 'selected' : ''}>Thẻ (Credit/Debit)</option>
                    <option value="COD"  ${param.method == 'COD'  ? 'selected' : ''}>Thanh toán khi nhận hàng (COD)</option>
                </select>

                <div id="cardFields" class="mt-3">
                    <label for="cardName">Tên in trên thẻ</label>
                    <input id="cardName" name="cardName" type="text" value="${param.cardName}" required/>

                    <label for="cardNumber">Số thẻ</label>
                    <input id="cardNumber" name="cardNumber" type="text"
                           pattern="^[0-9]{13,19}$" inputmode="numeric" placeholder="4111111111111111"
                           value="${param.cardNumber}" required/>

                    <div class="grid grid-2">
                        <div>
                            <label for="exp">Ngày hết hạn (MM/YY)</label>
                            <input id="exp" name="exp" type="text" pattern="^(0[1-9]|1[0-2])/[0-9]{2}$"
                                   placeholder="08/27" value="${param.exp}" required/>
                        </div>
                        <div>
                            <label for="cvv">CVV</label>
                            <input id="cvv" name="cvv" type="password" pattern="^[0-9]{3,4}$" maxlength="4" value="${param.cvv}" required/>
                        </div>
                    </div>
                </div>
            </fieldset>

            <div class="cluster mt-4">
                <a class="btn" href="cart?action=view">Quay lại giỏ hàng</a>
                <button class="btn btn-primary" type="submit">
                    Xác nhận thanh toán
                </button>
            </div>

        </form>
    </section>
</div>

<div class="container footer">
    <small>© <script>document.write(new Date().getFullYear())</script> Music Store.</small>
</div>

<script>
    (function(){
        var method = document.getElementById('method');
        var card   = document.getElementById('cardFields');
        function toggle() {
            if (!method) return;
            card.style.display = method.value === 'CARD' ? '' : 'none';
        }
        if (method) {
            method.addEventListener('change', toggle);
            toggle();
        }
    })();
</script>
<script>
    (function () {
        var submitBtn = document.querySelector('.btn.btn-primary[type="submit"]');
        if (!submitBtn) return;
        var form = submitBtn.closest('form');
        if (!form) return;

        form.addEventListener('submit', function (e) {
            e.preventDefault();

            if (!form.reportValidity()) return;

            alert('Đặt hàng thành công! Cảm ơn bạn đã lựa chọn cửa hàng chúng tôi.');
            window.location.replace('<c:url value="/index.jsp"/>');
        });
    })();
</script>
<script>
    (function(){
        var method = document.getElementById('method');
        var card   = document.getElementById('cardFields');

        // Lấy các input thuộc phần thẻ
        var cardInputs = card ? card.querySelectorAll('#cardName, #cardNumber, #exp, #cvv') : [];

        function setCardMode(on) {
            if (!card) return;
            // Hiện/ẩn phần nhập thẻ
            card.style.display = on ? '' : 'none';

            // Bật/tắt required + disabled cho input thẻ
            cardInputs.forEach(function(el){
                el.required = on;     // chỉ required khi chọn CARD
                el.disabled = !on;    // khi COD -> disabled để bỏ qua validation & submit
                if (!on) {
                    // (tuỳ chọn) xoá giá trị để tránh submit lại sau này
                    // el.value = '';
                    el.setCustomValidity(''); // clear custom validity nếu có
                }
            });
        }

        if (method) {
            method.addEventListener('change', function(){
                setCardMode(method.value === 'CARD');
            });
            // Khởi tạo theo giá trị hiện tại (khi load lại trang)
            setCardMode(method.value === 'CARD');
        }
    })();
</script>

</body>
</html>
