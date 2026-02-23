# Moim Backend (Spring Boot)

초경량 즉시 모임(iOS 앱) MVP를 위한 백엔드 구현입니다.

## 1) Overall Service Architecture

- `Auth Domain`
  - Kakao Access Token 검증 후 자동 계정 생성/로그인
  - Phone SMS 코드 요청/검증 후 자동 계정 생성/로그인
  - JWT Access Token 발급
- `Meetup Domain`
  - 모임 생성/조회/상세
  - 1탭 참여/취소
  - 정원 도달 시 자동 `FULL`
  - 내 모임(생성/참여/과거) 조회
- `Social Domain`
  - 팔로우/언팔로우
  - 팔로워/팔로잉/친구(상호 팔로우) 조회
  - 유저 검색
- `Chat Domain`
  - 모임 참여자 전용 채팅
  - 커서 기반 메시지 조회
- `Review Domain`
  - 모임 평점/리뷰 작성 및 조회
  - 개인 평점/리뷰 작성 및 조회

## 2) User Flow

1. 앱 실행
2. 로그인 (`Kakao` 또는 `SMS`)
3. 홈에서 모임 목록 확인 (`NOW`/`TODAY`/거리/카테고리 필터)
4. 1탭 참여 또는 30초 내 모임 생성
5. 내 모임에서 생성/참여/과거 이력 확인

## 3) Screen Structure ↔ API

- Home Screen
  - `GET /api/v1/meetups`
- Create Meetup
  - `POST /api/v1/meetups`
- Meetup Detail
  - `GET /api/v1/meetups/{meetupId}`
  - `POST /api/v1/meetups/{meetupId}/join`
  - `DELETE /api/v1/meetups/{meetupId}/join`
- My Meetups
  - `GET /api/v1/meetups/me`
- Social
  - `POST /api/v1/social/follows/{targetUserId}`
  - `DELETE /api/v1/social/follows/{targetUserId}`
  - `GET /api/v1/social/me`
  - `GET /api/v1/social/users?keyword=...`
- Meetup Chat
  - `POST /api/v1/meetups/{meetupId}/chat`
  - `GET /api/v1/meetups/{meetupId}/chat`
- Reviews
  - `POST /api/v1/meetups/{meetupId}/reviews`
  - `GET /api/v1/meetups/{meetupId}/reviews`
  - `POST /api/v1/users/{userId}/reviews`
  - `GET /api/v1/users/{userId}/reviews`

## 4) Data Model

- `app_users`
  - `id`, `auth_provider(KAKAO/PHONE)`, `provider_user_id`, `phone_number`, `nickname`
- `sms_verifications`
  - `id`, `phone_number`, `code`, `expires_at`, `verified_at`
- `meetups`
  - `id`, `title`, `activity_category`, `location_name`, `latitude`, `longitude`, `start_at`, `max_participants`, `description`, `status(OPEN/FULL/CLOSED)`, `host_user_id`
- `meetup_participants`
  - `id`, `meetup_id`, `user_id`, `joined_at`
  - Unique: `(meetup_id, user_id)`
- `follow_relations`
  - `id`, `follower_id`, `followee_id`, `created_at`
  - Unique: `(follower_id, followee_id)`
- `meetup_chat_messages`
  - `id`, `meetup_id`, `sender_user_id`, `content`, `created_at`
- `meetup_reviews`
  - `id`, `meetup_id`, `reviewer_user_id`, `rating(1-5)`, `comment`, `created_at`, `updated_at`
  - Unique: `(meetup_id, reviewer_user_id)`
- `user_reviews`
  - `id`, `reviewee_user_id`, `reviewer_user_id`, `meetup_id`, `rating(1-5)`, `comment`, `created_at`, `updated_at`
  - Unique: `(reviewee_user_id, reviewer_user_id, meetup_id)`

## 5) API Structure

### Auth

- `POST /api/v1/auth/kakao`
- `POST /api/v1/auth/sms/request`
- `POST /api/v1/auth/sms/verify`

### Meetups (JWT 필요)

- `GET /api/v1/meetups?time=NOW|TODAY|ALL&category=...&userLat=...&userLng=...&distanceKm=...`
- `POST /api/v1/meetups`
- `GET /api/v1/meetups/{meetupId}`
- `POST /api/v1/meetups/{meetupId}/join`
- `DELETE /api/v1/meetups/{meetupId}/join`
- `GET /api/v1/meetups/me`
- `POST /api/v1/meetups/{meetupId}/chat`
- `GET /api/v1/meetups/{meetupId}/chat?cursorId=...&size=...`
- `POST /api/v1/meetups/{meetupId}/reviews`
- `GET /api/v1/meetups/{meetupId}/reviews`

### Social (JWT 필요)

- `POST /api/v1/social/follows/{targetUserId}`
- `DELETE /api/v1/social/follows/{targetUserId}`
- `GET /api/v1/social/me`
- `GET /api/v1/social/users?keyword=...`

### User Reviews (JWT 필요)

- `POST /api/v1/users/{userId}/reviews`
- `GET /api/v1/users/{userId}/reviews`

## 6) System Architecture

- Spring Boot 3.4 + Spring Web + Spring Security + JPA(Hibernate)
- H2(In-memory) 기반 MVP
- JWT Stateless 인증
- 참여 처리 시 Pessimistic Lock으로 정원 초과 방지

## 7) MVP Development Roadmap

- Phase 1: 인증 + JWT + 사용자 자동 생성
- Phase 2: 모임 CRUD + 참여/취소 + 홈 필터
- Phase 3: 내 모임 + 오류 응답 표준화 + 검증 강화
- Phase 4: 운영 전환 준비(관측성, 캐시, 외부 SMS, RDB 전환)

## 8) Scalability Strategy

- DB: H2 -> PostgreSQL 전환, 인덱스 추가(`start_at`, `activity_category`, `host_user_id`, `meetup_id,user_id`)
- 캐시: 홈 피드/상세 응답 Redis 캐싱
- 이벤트: 참여/취소/채팅/리뷰 이벤트를 MQ로 분리하여 알림/통계 비동기 처리
- 락 전략: 트래픽 증가 시 분산락(Redis) 또는 DB 조건부 업데이트로 고도화
- 인증: SMS 공급자(Twilio/국내 SMS) 연동, Kakao API 실패 대비 재시도/서킷브레이커

## 현재 미구현 항목

- 커뮤니티 피드
- 사진 공유
- 결제
- 복잡한 프로필

## Run

로컬에 `Gradle` 또는 `Gradle Wrapper`가 필요합니다.

```bash
./gradlew bootRun
```

기본 DB 콘솔: `http://localhost:8080/h2-console`
