---
name: verify-qa-coverage
description: 자바 스프링 프로젝트에서 Service 로직 작성 또는 수정 시 대응하는 테스트 코드(QA 커버리지)가 작성되었는지 검증하는 스킬입니다.
---

# verify-qa-coverage

이 스킬은 Java Spring 프로젝트에서 `*Service.java` 파일(예: `AuthService.java`, `MeetupService.java`)에 새로운 비즈니스 로직을 추가하거나 수정했을 때, 해당 코드를 검증하는 테스트 코드가 제대로 작성되었는지 확인하기 위해 사용됩니다.

## 실행 조건
사용자가 새로운 Service 컴포넌트나 기능을 구현한 뒤, 다음 단계로 넘어가거나 PR을 준비할 때 이 스킬을 활용하여 테스트 누락 여부를 확인합니다.

## 검증 단계 (QA Coverage Verification Steps)

1. **대상 파일 식별**:
   - 최근 수정되었거나 새로 생성된 `src/main/java/.../*Service.java` 파일들을 식별합니다.

2. **테스트 파일 존재 여부 확인**:
   - 대상 Service 파일명에 대응하는 테스트 파일이 `src/test/java/.../*ServiceTest.java` 경로에 존재하는지 `find_by_name` 또는 파일 시스템 탐색을 통해 확인합니다.
   - 테스트 파일이 없다면 사용자에게 테스트 파일 생성이 필요하다고 알리고, 초안 작성을 제안합니다.

3. **테스트 메서드 커버리지 분석**:
   - Service 클래스 내의 `public` 메서드 목록을 파악합니다.
   - 식별된 `*ServiceTest.java` 파일 내에 해당 `public` 메서드들의 정상/예외 케이스를 커버하는 `@Test`, `@ParameterizedTest` 등의 애노테이션이 붙은 테스트 메서드가 존재하는지 `view_file`이나 `view_code_item`으로 확인합니다.
   - 누락된 테스트 케이스가 있다면 사용자에게 알려주고, 테스트 코드 작성을 제안하거나 직접 작성합니다.

4. **테스트 실행 및 결과 확인**:
   - 테스트 코드가 존재한다면, 터미널 도구(`run_command`)를 사용하여 해당 테스트를 실행합니다.
   - 실행 명령어 예시: `./gradlew test --tests *YourServiceTest`
   - 테스트가 실패하거나 빌드 에러가 발생하면 로그를 분석하여 수정 작업을 진행합니다.

5. **결과 리포팅**:
   - 검증이 완료되면, 대상 Service 클래스의 주요 로직 중 테스트가 작성된 부분과 누락된 부분(추후 보완점)을 간결하게 요약하여 사용자에게 보고합니다.
