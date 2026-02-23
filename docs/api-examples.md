# API Examples

## 1) SMS 로그인

```bash
curl -X POST http://localhost:8080/api/v1/auth/sms/request \
  -H 'Content-Type: application/json' \
  -d '{"phoneNumber":"01012341234"}'
```

```bash
curl -X POST http://localhost:8080/api/v1/auth/sms/verify \
  -H 'Content-Type: application/json' \
  -d '{"phoneNumber":"01012341234","code":"123456"}'
```

## 2) 모임 생성

```bash
curl -X POST http://localhost:8080/api/v1/meetups \
  -H 'Authorization: Bearer <ACCESS_TOKEN>' \
  -H 'Content-Type: application/json' \
  -d '{
    "title":"감튀 같이 먹어요",
    "activityCategory":"FOOD_CAFE",
    "locationName":"강남역 11번 출구",
    "latitude":37.4981,
    "longitude":127.0276,
    "startAt":"2026-02-19T20:00:00",
    "maxParticipants":4,
    "description":"30분만 가볍게"
  }'
```

## 3) 홈 목록 조회

```bash
curl 'http://localhost:8080/api/v1/meetups?time=TODAY&category=FOOD_CAFE&userLat=37.4981&userLng=127.0276&distanceKm=3' \
  -H 'Authorization: Bearer <ACCESS_TOKEN>'
```

## 4) 1탭 참여 / 나가기

```bash
curl -X POST http://localhost:8080/api/v1/meetups/1/join \
  -H 'Authorization: Bearer <ACCESS_TOKEN>'
```

```bash
curl -X DELETE http://localhost:8080/api/v1/meetups/1/join \
  -H 'Authorization: Bearer <ACCESS_TOKEN>'
```

## 5) 내 모임

```bash
curl http://localhost:8080/api/v1/meetups/me \
  -H 'Authorization: Bearer <ACCESS_TOKEN>'
```

## 6) 팔로우 / 언팔로우 / 친구 조회

```bash
curl -X POST http://localhost:8080/api/v1/social/follows/2 \
  -H 'Authorization: Bearer <ACCESS_TOKEN>'
```

```bash
curl -X DELETE http://localhost:8080/api/v1/social/follows/2 \
  -H 'Authorization: Bearer <ACCESS_TOKEN>'
```

```bash
curl http://localhost:8080/api/v1/social/me \
  -H 'Authorization: Bearer <ACCESS_TOKEN>'
```

## 7) 모임 채팅

```bash
curl -X POST http://localhost:8080/api/v1/meetups/1/chat \
  -H 'Authorization: Bearer <ACCESS_TOKEN>' \
  -H 'Content-Type: application/json' \
  -d '{"content":"지금 11번 출구 앞이에요"}'
```

```bash
curl 'http://localhost:8080/api/v1/meetups/1/chat?size=30' \
  -H 'Authorization: Bearer <ACCESS_TOKEN>'
```

## 8) 모임 리뷰 + 개인 리뷰

```bash
curl -X POST http://localhost:8080/api/v1/meetups/1/reviews \
  -H 'Authorization: Bearer <ACCESS_TOKEN>' \
  -H 'Content-Type: application/json' \
  -d '{"rating":5,"comment":"짧고 재밌었어요"}'
```

```bash
curl http://localhost:8080/api/v1/meetups/1/reviews \
  -H 'Authorization: Bearer <ACCESS_TOKEN>'
```

```bash
curl -X POST http://localhost:8080/api/v1/users/2/reviews \
  -H 'Authorization: Bearer <ACCESS_TOKEN>' \
  -H 'Content-Type: application/json' \
  -d '{"meetupId":1,"rating":5,"comment":"시간 약속 잘 지켜요"}'
```

```bash
curl http://localhost:8080/api/v1/users/2/reviews \
  -H 'Authorization: Bearer <ACCESS_TOKEN>'
```
