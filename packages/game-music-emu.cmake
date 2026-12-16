# Bitbucket retired the old repo. GitHub has the shared history, but the
# last four README-only migration commits were exclusive to Bitbucket.
# This incremental bundle preserves those exact Git objects archived at
# https://archive.softwareheritage.org/swh:1:rev:a5216b1dafe476b6de36a316a151c64df575197a
set(gme_origin "${CMAKE_CURRENT_BINARY_DIR}/game-music-emu-origin.git")
set(gme_tail "${CMAKE_CURRENT_LIST_DIR}/game-music-emu-migration.bundle")
ExternalProject_Add(game-music-emu
    GIT_REPOSITORY "${gme_origin}"
    GIT_TAG ${MPV_HT_DEPENDENCY_BASE_game-music-emu}
    SOURCE_DIR ${SOURCE_LOCATION}
    UPDATE_COMMAND ""
    CONFIGURE_COMMAND ${EXEC} CONF=1 cmake -H<SOURCE_DIR> -B<BINARY_DIR>
        -DCMAKE_BUILD_TYPE=Release
        -DCMAKE_TOOLCHAIN_FILE=${TOOLCHAIN_FILE}
        -DCMAKE_INSTALL_PREFIX=${MINGW_INSTALL_PREFIX}
        -DCMAKE_FIND_ROOT_PATH=${MINGW_INSTALL_PREFIX}
        -DBUILD_SHARED_LIBS=OFF
        -DENABLE_UBSAN=NO
    BUILD_COMMAND ${MAKE} -C <BINARY_DIR>
    INSTALL_COMMAND ${MAKE} -C <BINARY_DIR> install
    LOG_DOWNLOAD 1 LOG_UPDATE 1 LOG_CONFIGURE 1 LOG_BUILD 1 LOG_INSTALL 1
)

ExternalProject_Add_Step(game-music-emu restore-origin
    DEPENDEES mkdir
    DEPENDERS download
    INDEPENDENT TRUE
    DEPENDS "${gme_tail}"
    COMMAND git init --bare --quiet --initial-branch=master "${gme_origin}"
    COMMAND git -C "${gme_origin}" fetch --no-tags https://github.com/libgme/game-music-emu.git
        a39d934435d1c76b806820964e924bda3d6315df:refs/heads/base
    COMMAND git -C "${gme_origin}" bundle verify "${gme_tail}"
    COMMAND git -C "${gme_origin}" fetch --no-tags "${gme_tail}"
        refs/heads/bitbucket-archive:refs/heads/master
    COMMENT "Restore the pinned game-music-emu origin"
)
force_rebuild_git(game-music-emu)
cleanup(game-music-emu install)
